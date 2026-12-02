#!/bin/bash
# =============================================================================
# gateway-restart-repair.sh — 修复 agent DB lease 失效 + 卡住的投递条目
#
# 【为什么需要它】
#   2026-12-02 实测: agent X 报 SQLite session reclamation commit checkpoint expired,
#   每 60 秒一次。根因链(全部实测):
#     飞书消息 id 失效 → reply API 返 99992354 → delivery entry 状态 unknown_after_send
#     → refusing blind replay → 要重投必须先 patch 目标 agent 的 session DB
#     → 该 agent 的 lease 已失效 → 拒绝 → entry 永远 settlement_pending → 无限重试
#   ★ Gateway 重启只���【搬家】: 会修好一批 agent 的 lease,
#     而卡住的投递条目转而阻塞下一个目标 agent。
#     ⇒ 必须停机后跑 doctor --fix,让它一次性把 lease 与队列都修好。
#
# 【谁执行】
#   ★ 必须由 Owner 在自己的终端执行 —— 本脚本会停掉 Gateway,
#     而运行本脚本的 agent 本身就住在那个 Gateway 里(自杀)。
#     也不要用 systemd: ZP 的既定规则是「不要替他动 systemd」。
#
# 【用法】
#   bash scripts/gateway-restart-repair.sh              # 预演(默认,不执行任何改动)
#   bash scripts/gateway-restart-repair.sh --execute    # 真执行
#
# 【安全设计】
#   1. 默认 DRY RUN:只打印将要执行的命令与验证步骤,不做任何改动
#   2. --execute 才真正执行,且执行前必做备份
#   3. 备份放 /tmp/openclaw/,带时间戳,不碰仓库
#   4. 结束时打印验证数据(lease 数 / 错误计数),便于确认是否真的修好
# =============================================================================
set -uo pipefail

EXEC=0
[ "${1:-}" = "--execute" ] && EXEC=1

LOG=/home/zhiping/.openclaw/logs
STAMP=$(date +%Y%m%d-%H%M%S)
BAK=/tmp/openclaw

log() { echo "[$(date "+%Y-%m-%d %H:%M:%S")] $*"; }

echo "════════════════════════════════════════════════════════════"
echo " Gateway 修复运行手册  (模式: $([ $EXEC -eq 1 ] && echo "★执行★" || echo "预演"))"
echo "════════════════════════════════════════════════════════════"

# ── 现状快照(只读) ──
log "采集修复前状态..."
GW=$(pgrep -f "openclaw.*dist/index.js" | head -1)
if [ -n "$GW" ]; then
  RSS=$(awk '/VmRSS/{printf "%d MiB", $2/1024}' /proc/$GW/status 2>/dev/null)
  UPT=$(ps -p "$GW" -o etime= 2>/dev/null | tr -d " ")
  log "Gateway pid=$GW uptime=$UPT rss=$RSS"
fi
PRE_ERR=$(journalctl --user -u openclaw-gateway --since "-1 hour" --no-pager 2>/dev/null | grep -c "reclamation commit checkpoint expired")
log "近 1 小时 reclaim 错误数: $PRE_ERR"

# ── 备份 ──
log "备份 agent DB 与 state DB 到 $BAK/$STAMP/"
mkdir -p "$BAK/$STAMP"
for f in /home/zhiping/.openclaw/agents/*/agent/openclaw-agent.sqlite; do
  [ -f "$f" ] || continue
  A=$(basename "$(dirname "$(dirname "$f")")")
  cp -p "$f" "$BAK/$STAMP/$A-agent.sqlite" 2>/dev/null && log "  ✓ $A-agent.sqlite"
done
cp -p /home/zhiping/.openclaw/state/openclaw.sqlite "$BAK/$STAMP/openclaw-state.sqlite" 2>/dev/null && log "  ✓ openclaw-state.sqlite"

# ── 修复步骤 ──
echo ""
echo "── 步骤 ──"
echo "  1) 停 Gateway(必须停,doctor 需要独占 state DB)"
echo "       openclaw gateway stop"
echo "  2) 跑修复(lease + 队列 + startup migrations + 升级残留)"
echo "       openclaw doctor --fix --yes"
echo "       (若报 state database is busy,说明 Gateway 没停干净)"
echo "  3) 起 Gateway"
echo "       openclaw gateway start"
echo "  4) 验证(见下方命令)"
echo ""

if [ $EXEC -eq 0 ]; then
  echo "════════════════════════════════════════════════════════════"
  echo " 预演结束,未做任何改动。确认无误后加 --execute 重跑。"
  echo "════════════════════════════════════════════════════════════"
  echo ""
  echo "★ 提醒:本脚本会停掉 Gateway —— 请在【自己的终端】跑,不要让 agent 跑(会自杀)。"
  exit 0
fi

echo "════════════════════════════════════════════════════════════"
echo " ★ 开始执行"
echo "════════════════════════════════════════════════════════════"
log "1/3 停 Gateway..."
openclaw gateway stop 2>&1 | tail -3 | sed "s/^/    /"
sleep 8
if pgrep -f "openclaw.*dist/index.js" > /dev/null; then
  log "  ⚠️ Gateway 仍在运行,再等 10s"
  sleep 10
fi
if pgrep -f "openclaw.*dist/index.js" > /dev/null; then
  log "  ✗ Gateway 停不掉,中止(避免 doctor 与运行中的实例抢 state DB)"
  exit 1
fi
log "  ✓ Gateway 已停"

log "2/3 跑 doctor --fix..."
openclaw doctor --fix --yes 2>&1 | tail -30 | sed "s/^/    /"
FIX_RC=${PIPESTATUS[0]}
log "  doctor --fix rc=$FIX_RC"

log "3/3 起 Gateway..."
openclaw gateway start 2>&1 | tail -3 | sed "s/^/    /"
sleep 20

NEWGW=$(pgrep -f "openclaw.*dist/index.js" | head -1)
if [ -z "$NEWGW" ]; then
  log "  ✗ Gateway 没起来!请手动: openclaw gateway start"
  exit 1
fi
log "  ✓ Gateway 已起 pid=$NEWGW"

log "等待 90s 让投递队列跑一轮,然后验证..."
sleep 90

echo ""
echo "════════════════════════════════════════════════════════════"
echo " 验证"
echo "════════════════════════════════════════════════════════════"
POST_ERR=$(journalctl --user -u openclaw-gateway --since "-2 min" --no-pager 2>/dev/null | grep -c "reclamation commit checkpoint expired")
echo "  reclaim 错误: 修复前 1h=$PRE_ERR → 修复后 2min=$POST_ERR"
if [ "$POST_ERR" -eq 0 ]; then
  echo "  ✅ 已清零"
else
  echo "  ⚠️ 仍在报错 → 若非零,说明队列里还有别的问题,查 journalctl -u openclaw-gateway"
fi
echo ""
echo "  剩余非终态投递条目(应为 0):"
python3 - <<'PYEOF'
import os, sqlite3
p = os.path.expanduser("~/.openclaw/state/openclaw.sqlite")
try:
    c = sqlite3.connect("file:" + p + "?mode=ro", uri=True, timeout=8)
    rows = c.execute("SELECT id, recovery_state, retry_count FROM delivery_queue_entries WHERE recovery_state NOT LIKE 'completed%'").fetchall()
    for r in rows:
        print("   ", r[0][:40], r[1], "retries=", r[2])
    if not rows:
        print("    (无 — 队列已全部终态)")
    c.close()
except Exception as e:
    print("    读取失败:", e)
PYEOF
echo ""
echo "  备份位置: $BAK/$STAMP/"
echo "  完整日志: journalctl --user -u openclaw-gateway --since '-5 min'"