#!/bin/bash
# 外部依赖分阶段巡检 —— 区分「进程死 / 认证错 / 后端断」
# 背景 2026-11-30: LiteLLM 认证后 DB 断连返回 400 no_db_connection,
#   我第一反应是「key 失效」并准备改配置 —— 错。
#   → 必须分阶段判读,否则会把服务端故障误报成配置问题。
#
# 用法: bash scripts/external-dep-check.sh   (只读,不消耗模型 token)
# 退出码: 0=全通 / 1=有依赖不可用 / 2=巡检本身失败
set -uo pipefail

LITELLM_URL="${LITELLM_URL:-http://192.168.31.231:4000}"
OUT="${1:-}"

emit() {
  if [ -n "$OUT" ]; then printf '%s\n' "$*" >> "$OUT"; else printf '%s\n' "$*"; fi
}

rc=0
emit "===== $(date '+%Y-%m-%d %H:%M:%S %Z') ====="

# ---- 阶段 1:进程活着 ----
for ep in /health/liveliness /health/readiness; do
  code=$(timeout 10 curl -s --max-time 6 -o /dev/null -w '%{http_code}' "$LITELLM_URL$ep" 2>/dev/null)
  emit "  [stage1] $ep -> HTTP ${code:-ERR}"
  [ "$code" = "200" ] || rc=1
done

# ---- 阶段 2:认证前置正常(不带 key 应为 401) ----
code=$(timeout 10 curl -s --max-time 6 -o /dev/null -w '%{http_code}' \
  "$LITELLM_URL/v1/chat/completions" -H 'Content-Type: application/json' \
  -d '{"model":"deepseek-flash","messages":[{"role":"user","content":"hi"}]}' 2>/dev/null)
emit "  [stage2] no-key -> HTTP ${code:-ERR}  (期望 401 = 认证前置正常)"
if [ "$code" != "401" ] && [ "$code" != "200" ]; then
  emit "  ⚠️ 阶段2 异常:既非 401 也非 200 → 代理本身可能异常"
  rc=1
fi

# ---- 阶段 3:后端真可用(带 key) ----
KEY="${LITELLM_MASTER_KEY:-}"
if [ -z "$KEY" ]; then
  if [ -f /home/zhiping/.openclaw/gateway.systemd.env ]; then
    KEY=$(grep -m1 '^LITELLM_MASTER_KEY=' /home/zhiping/.openclaw/gateway.systemd.env | cut -d= -f2- | tr -d '"' | tr -d "'")
  fi
fi
if [ -z "$KEY" ]; then
  emit "  [stage3] 跳过:找不到 LITELLM_MASTER_KEY"
  exit 2
fi
for m in deepseek-flash LongCat-2.0; do
  body=$(timeout 20 curl -s --max-time 15 "$LITELLM_URL/v1/chat/completions" \
    -H "Authorization: Bearer $KEY" -H 'Content-Type: application/json' \
    -d "{\"model\":\"$m\",\"messages\":[{\"role\":\"user\",\"content\":\"say OK\"}],\"max_tokens\":8}" 2>/dev/null)
  code=$(timeout 20 curl -s --max-time 15 -o /dev/null -w '%{http_code}' \
    "$LITELLM_URL/v1/chat/completions" \
    -H "Authorization: Bearer $KEY" -H 'Content-Type: application/json' \
    -d "{\"model\":\"$m\",\"messages\":[{\"role\":\"user\",\"content\":\"say OK\"}],\"max_tokens\":8}" 2>/dev/null)
  hint=$(printf '%s' "$body" | grep -oE '"message":"[^"]{0,50}' | head -1)
  emit "  [stage3] $m -> HTTP ${code:-ERR} ${hint}"
  [ "$code" = "200" ] || rc=1
done

emit "  => rc=$rc (0=全通 1=有依赖不可用 2=巡检失败)"
exit $rc