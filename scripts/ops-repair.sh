#!/bin/bash
# =============================================================================
# ops-repair.sh — 一次搞定三件事（Owner 执行）
#
# 【解决的问题】
#   1. scout/work agent 报 SQLite session reclamation commit checkpoint expired
#      每 60 秒一次（scout 近 24h 18858 次）
#      根因: 飞书消息 id 失效 → reply API 返 99992354 → delivery entry 状态
#            unknown_after_send → refusing blind replay → 要重投必须先 patch 目标
#            agent 的 session DB → 该 agent 的 lease 已失效 → 拒绝 → 无限重试
#      修法: 停 Gateway 后 doctor --fix（一次解开 lease / 队列 / startup migrations
#            / 591MB 升级残留）
#
#   2. 会话 contextTokens 被钉死在小值
#      根因: 会话 ctx 精确等于配置里声明的 contextWindow，与模型实际能力无关
#            ollama/qwen3:4b-instruct 声明 8192,实际 262144（差 32 倍）
#      修法: 改声明值（不是删模型 —— 删掉会失去最后一个本地、不依赖上游的选择）
#
#   3. 顺带把 openclaw.json 备份到 /tmp/openclaw/<时间戳>/
#
# 【执行顺序很重要】
#   改 openclaw.json 必须【先于】重启 —— 模型表在 Gateway 启动时加载。
#   所以顺序是: 备份 → 改 ctx → 停 Gateway → doctor --fix → 起 Gateway → 验证
#   （若先重启再改 ctx,改动要等下一次重启才生效,等于白改一次）
#
# 【谁执行】
#   ★ 必须由 Owner 在自己的终端执行 —— 本脚本会停掉 Gateway,
#     而运行它的 agent 本身就住在那个 Gateway 里（自杀）。
#   也不用 systemd: ZP 的既定规则是「不要替他动 systemd」。
#
# 【用法】
#   bash scripts/ops-repair.sh              # 预演(默认,不动任何东西)
#   bash scripts/ops-repair.sh --execute    # 真执行
#
# 【安全设计】
#   1. 默认 DRY RUN
#   2. --execute 时先备份 openclaw.json + 8 个 agent DB + state DB
#   3. 停不掉 Gateway 就中止（避免 doctor 与运行中的实例抢 state DB）
#   4. 结束时打印修复前/后对比数据，便于确认是否真的修好
# =============================================================================
set -uo pipefail

EXEC=0
[ "${1:-}" = "--execute" ] && EXEC=1

CFG=/home/zhiping/.openclaw/openclaw.json
BAK=/tmp/openclaw
STAMP=$(date +%Y%m%d-%H%M%S)
BAKDIR="$BAK/$STAMP"

log() { echo "[$(date "+%Y-%m-%d %H:%M:%S")] $*"; }

echo "════════════════════════════════════════════════════════════"
echo " ops-repair  (模式: $([ $EXEC -eq 1 ] && echo "★执行★" || echo "预演"))"
echo "════════════════════════════════════════════════════════════"

# ── 修复前状态 ──
log "采集修复前状态..."
GW=$(pgrep -f "openclaw.*dist/index.js" | head -1)
if [ -n "$GW" ]; then
  RSS=$(awk '/VmRSS/{printf "%d MiB", $2/1024}' /proc/$GW/status 2>/dev/null)
  UPT=$(ps -p "$GW" -o etime= 2>/dev/null | tr -d " ")
  log "Gateway pid=$GW uptime=$UPT rss=$RSS"
fi
PRE_ERR=$(journalctl --user -u openclaw-gateway --since "-1 hour" --no-pager 2>/dev/null | grep -c "reclamation commit checkpoint expired")
PRE_PEND=$(python3 -c "import os,sqlite3;p=os.path.expanduser('~/.openclaw/state/openclaw.sqlite');c=sqlite3.connect('file:'+p+'?mode=ro',uri=True,timeout=8);print(c.execute(\"SELECT COUNT(*) FROM delivery_queue_entries WHERE recovery_state NOT LIKE 'completed%'\").fetchone()[0])" 2>/dev/null || echo "?")
log "近 1 小时 reclaim 错误=$PRE_ERR   非终态投递条目=$PRE_PEND"

# ── 步骤 1: 备份 ──
log "备份 → $BAKDIR/"
mkdir -p "$BAKDIR"
cp -p "$CFG" "$BAKDIR/openclaw.json" 2>/dev/null && log "  ✓ openclaw.json"
for f in /home/zhiping/.openclaw/agents/*/agent/openclaw-agent.sqlite; do
  [ -f "$f" ] || continue
  A=$(basename "$(dirname "$(dirname "$f")")")
  cp -p "$f" "$BAKDIR/$A-agent.sqlite" 2>/dev/null && log "  ✓ $A-agent.sqlite"
done
cp -p /home/zhiping/.openclaw/state/openclaw.sqlite "$BAKDIR/openclaw-state.sqlite" 2>/dev/null && log "  ✓ openclaw-state.sqlite"

# ── 步骤 2: 修 ctx 声明 ──
echo ""
echo "── 步骤 2/5: 修正 ollama contextWindow 声明 ──"
EXEC_FLAG=$EXEC python3 - <<'PYEOF'
import json, os, urllib.request
cfg_path = os.path.expanduser("~/.openclaw/openclaw.json")
cfg = json.load(open(cfg_path))
ov = (cfg.get("models", {}).get("providers") or {}).get("ollama") or {}
try:
    tags = json.load(urllib.request.urlopen("http://172.18.160.1:11434/api/tags", timeout=10))
    real = {m.get("name"): (m.get("details") or {}).get("context_length") for m in tags.get("models", [])}
except Exception as e:
    real = {}
    print("    (取 ollama 实际能力失败:", e, ") — 跳过本步")
changed = 0
for m in (ov.get("models") or []):
    mid, decl = m.get("id"), m.get("contextWindow")
    act = real.get(mid)
    if act and decl and int(act) > int(decl):
        print(f"    ollama/{mid}: {decl} → {act}")
        m["contextWindow"] = int(act)
        changed += 1
# ★ 只有真正执行时才写盘 —— 预演模式绝不能改配置
if changed and os.environ.get("EXEC_FLAG") == "1":
    open(cfg_path, "w").write(json.dumps(cfg, ensure_ascii=False, indent=2) + "\n")
    print(f"    已写盘,改写 {changed} 处")
elif changed:
    print(f"    [预演] 将改写 {changed} 处,未落盘")
else:
    print(f"    无需修改(声明值已是实际值)")
PYEOF

# ── 步骤 3-5 ──
echo ""
echo "── 步骤 3/5: 停 Gateway ──"
echo "── 步骤 4/5: openclaw doctor --fix --yes ──"
echo "── 步骤 5/5: 起 Gateway + 验证 ──"
echo ""

if [ $EXEC -eq 0 ]; then
  echo "════════════════════════════════════════════════════════════"
  echo " 预演结束,未做任何改动。确认后加 --execute 重跑。"
  echo "════════════════════════════════════════════════════════════"
  echo ""
  echo "★ 提醒:本脚本会停掉 Gateway —— 请在【自己的终端】跑,不要让 agent 跑(会自杀)。"
  exit 0
fi

echo "════════════════════════════════════════════════════════════"
echo " ★ 开始执行"
echo "════════════════════════════════════════════════════════════"
log "3/5 停 Gateway..."
openclaw gateway stop 2>&1 | tail -3 | sed "s/^/    /"
sleep 8
if pgrep -f "openclaw.*dist/index.js" > /dev/null; then
  log "  ⚠️ 仍在运行,再等 10s"; sleep 10
fi
if pgrep -f "openclaw.*dist/index.js" > /dev/null; then
  log "  ✗ Gateway 停不掉,中止(避免 doctor 与运行中的实例抢 state DB)"
  log "  回滚 ctx: cp $BAKDIR/openclaw.json $CFG"
  exit 1
fi
log "  ✓ Gateway 已停"

log "4/5 跑 doctor --fix..."
openclaw doctor --fix --yes 2>&1 | tail -30 | sed "s/^/    /"
log "  doctor --fix rc=${PIPESTATUS[0]}"

log "5/5 起 Gateway..."
openclaw gateway start 2>&1 | tail -3 | sed "s/^/    /"
sleep 25
NEWGW=$(pgrep -f "openclaw.*dist/index.js" | head -1)
if [ -z "$NEWGW" ]; then
  log "  ✗ Gateway 没起来!请手动: openclaw gateway start"
  log "  回滚: cp $BAKDIR/openclaw.json $CFG && openclaw gateway restart"
  exit 1
fi
log "  ✓ Gateway 已起 pid=$NEWGW"
log "等 90s 让投递队列跑一轮..."
sleep 90

echo ""
echo "════════════════════════════════════════════════════════════"
echo " 验证"
echo "════════════════════════════════════════════════════════════"
POST_ERR=$(journalctl --user -u openclaw-gateway --since "-2 min" --no-pager 2>/dev/null | grep -c "reclamation commit checkpoint expired")
echo "  reclaim 错误: 修复前 1h=$PRE_ERR → 修复后 2min=$POST_ERR"
[ "$POST_ERR" -eq 0 ] && echo "  ✅ 已清零" || echo "  ⚠️ 仍在报错 → 查 journalctl --user -u openclaw-gateway"
echo ""
echo "  非终态投递条目(应为 0):"
python3 - <<'PYEOF'
import os, sqlite3
p = os.path.expanduser("~/.openclaw/state/openclaw.sqlite")
try:
    c = sqlite3.connect("file:" + p + "?mode=ro", uri=True, timeout=8)
    rows = c.execute("SELECT id, recovery_state, retry_count FROM delivery_queue_entries WHERE recovery_state NOT LIKE 'completed%'").fetchall()
    for r in rows: print("   ", r[0][:40], r[1], "retries=", r[2])
    if not rows: print("    (无 — 队列已全部终态)")
    c.close()
except Exception as e:
    print("    读取失败:", e)
PYEOF
echo ""
echo "  ollama ctx 声明(改后):"
python3 - <<'PYEOF'
import json, os
cfg = json.load(open(os.path.expanduser("~/.openclaw/openclaw.json")))
ov = (cfg.get("models", {}).get("providers") or {}).get("ollama") or {}
for m in (ov.get("models") or []):
    print("    ollama/" + str(m.get("id")) + ": contextWindow=" + str(m.get("contextWindow")))
PYEOF
echo ""
echo "  备份位置: $BAKDIR"
echo "  回滚: cp $BAKDIR/openclaw.json $CFG && openclaw gateway restart"