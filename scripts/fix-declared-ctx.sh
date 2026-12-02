#!/bin/bash
# =============================================================================
# fix-declared-ctx.sh — 修正 openclaw.json 里 ollama 模型的 contextWindow 声明
#
# 【为什么需要它】(2026-12-03 实测)
#   会话记录的 contextTokens 【精确等于配置里声明的 contextWindow】,
#   与模型实际能力无关:
#     ollama/qwen3:4b-instruct   声明 8192    实际 262144  (差 32 倍)
#     ollama/qwen3.6:27b          声明 131072  实际 262144
#   而 qwen3:4b-instruct 功能完全正常(实测 status=200 / outputs:1 / PONG)。
#
#   ⇒ 兜底项本身没问题,【声明值偏小】才是问题:
#     一旦 fallback 落到它,会话 ctx 被永久写成 8192 → 之后任何 >8k 的输入都必然
#     Context overflow,且反复发生。
#
#   影响面: 9 条链末位(defaults + 8 个 agent)引用 qwen3:4b-instruct。
#
# 【为什么不删掉这个兜底】
#   删掉 → 失去最后一个【本地、不依赖任何上游】的选择
#          (MiniMax 会 429、LiteLLM 已 400 no_db_connection 自 12-02 起未恢复)
#   改声明 → 兜底仍在,只是不再把 ctx 钉在 8k
#
# 【谁执行】
#   ★ 必须由 Owner 执行 —— 本脚本会改写 openclaw.json(provider 模型链),
#     按既定约束「修改 openclaw.json 的 provider 凭据/模型链需 ZP 明确批准」。
#     本脚本默认 DRY RUN,不写任何东西。
#
# 【用法】
#   bash scripts/fix-declared-ctx.sh              # 预演(默认)
#   bash scripts/fix-declared-ctx.sh --execute    # 真执行(会备份并改写)
#
# 【安全设计】
#   1. 默认 DRY RUN
#   2. --execute 时先备份到 /tmp/openclaw/,带时间戳,不碰 git 仓库
#   3. 只改 contextWindow 这一个字段,其余字节不动
#   4. 改完打印 diff,便于回滚
# =============================================================================
set -uo pipefail

EXEC=0
[ "${1:-}" = "--execute" ] && EXEC=1

CFG=/home/zhiping/.openclaw/openclaw.json
BAK=/tmp/openclaw
STAMP=$(date +%Y%m%d-%H%M%S)

log() { echo "[$(date "+%Y-%m-%d %H:%M:%S")] $*"; }

echo "════════════════════════════════════════════════════════════"
echo " 修正 ollama contextWindow 声明  (模式: $([ $EXEC -eq 1 ] && echo "★执行★" || echo "预演"))"
echo "════════════════════════════════════════════════════════════"

log "当前声明值与 ollama 实际能力:"
python3 - <<'PYEOF'
import json, os, urllib.request
cfg = json.load(open(os.path.expanduser("~/.openclaw/openclaw.json")))
ov = (cfg.get("models", {}).get("providers") or {}).get("ollama") or {}
try:
    tags = json.load(urllib.request.urlopen("http://172.18.160.1:11434/api/tags", timeout=10))
    real = {m.get("name"): (m.get("details") or {}).get("context_length") for m in tags.get("models", [])}
except Exception as e:
    real = {}
    print("    (取 ollama 实际值失败:", e, ")")
for m in (ov.get("models") or []):
    mid = m.get("id")
    decl = m.get("contextWindow")
    act = real.get(mid)
    flag = "一致" if act and int(act) == int(decl) else ("★偏小" if act and int(act) > int(decl) else "")
    print(f"    ollama/{mid:24} 声明={str(decl):>8} 实际={str(act):>8}  {flag}")
PYEOF

echo "── 将要改的内容 ──"
python3 - <<'PYEOF'
import json, os, urllib.request
cfg = json.load(open(os.path.expanduser("~/.openclaw/openclaw.json")))
ov = (cfg.get("models", {}).get("providers") or {}).get("ollama") or {}
try:
    tags = json.load(urllib.request.urlopen("http://172.18.160.1:11434/api/tags", timeout=10))
    real = {m.get("name"): (m.get("details") or {}).get("context_length") for m in tags.get("models", [])}
except Exception:
    real = {}
for m in (ov.get("models") or []):
    mid = m.get("id")
    decl = m.get("contextWindow")
    act = real.get(mid)
    if act and int(act) > int(decl):
        print(f"    ollama/{mid:24} {decl} → {act}   (+{int(act)-int(decl)})")
PYEOF

if [ $EXEC -eq 0 ]; then
  echo ""
  echo "════════════════════════════════════════════════════════════"
  echo " 预演结束,未做任何改动。确认后加 --execute 重跑。"
  echo "════════════════════════════════════════════════════════════"
  exit 0
fi

echo "════════════════════════════════════════════════════════════"
echo " ★ 开始执行"
echo "════════════════════════════════════════════════════════════"
log "备份 openclaw.json → $BAK/$STAMP/"
mkdir -p "$BAK/$STAMP"
cp -p "$CFG" "$BAK/$STAMP/openclaw.json" && log "  ✓ 已备份"

log "改写 contextWindow(只动这一个字段)..."
python3 - <<'PYEOF'
import json, os, urllib.request
cfg_path = os.path.expanduser("~/.openclaw/openclaw.json")
raw = open(cfg_path).read()
cfg = json.loads(raw)
ov = (cfg.get("models", {}).get("providers") or {}).get("ollama") or {}
try:
    tags = json.load(urllib.request.urlopen("http://172.18.160.1:11434/api/tags", timeout=10))
    real = {m.get("name"): (m.get("details") or {}).get("context_length") for m in tags.get("models", [])}
except Exception:
    real = {}
changed = 0
for m in (ov.get("models") or []):
    mid = m.get("id")
    decl = m.get("contextWindow")
    act = real.get(mid)
    if act and int(act) > int(decl):
        print(f"    ollama/{mid}: {decl} → {act}")
        m["contextWindow"] = int(act)
        changed += 1
if changed:
    open(cfg_path, "w").write(json.dumps(cfg, ensure_ascii=False, indent=2) + "\n")
print(f"    改写 {changed} 处")
PYEOF

log "验证:"
python3 - <<'PYEOF'
import json, os
cfg = json.load(open(os.path.expanduser("~/.openclaw/openclaw.json")))
ov = (cfg.get("models", {}).get("providers") or {}).get("ollama") or {}
for m in (ov.get("models") or []):
    print(f"    ollama/{m.get('id'):24} contextWindow={m.get('contextWindow')}")
PYEOF
echo ""
echo "  diff(与备份比):"
diff -u "$BAK/$STAMP/openclaw.json" "$CFG" | head -30 | sed "s/^/    /"
echo ""
echo "  回滚方法: cp $BAK/$STAMP/openclaw.json $CFG"
echo ""
echo "  ⚠️ 改完需要 Gateway 重启才生效(模型表在启动时加载)。"
echo "     若同时要修 scout 的 lease 故障,直接跑:"
echo "       bash scripts/gateway-restart-repair.sh --execute"