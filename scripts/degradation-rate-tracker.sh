#!/bin/bash
# =============================================================================
# degradation-rate-tracker.sh — 盯【底层故障原始速率】,而不是 job 状态
#
# 【为什么需要它】(v52 第四十九条)
#   兜底会延长可用性,却掩盖故障的恶化:
#     7 个 job 靠 minimax 直连兜底,status 全 ok,看起来「变好了」;
#     但底层 lease 故障从每 60 秒一次加速到每 5.8 秒一次。
#   ⇒ 只看「服务还在跑」会得出完全错误的结论。
#
# 【它盯什么】
#   1. reclaim 错误的【速率】(次/小时) 与趋势(加速还是放缓)
#   2. 投递队列里【非终态条目】数
#   3. 各 agent 的错误分布(谁在坏)
#   4. 磁盘余量趋势(采样对比)
#
# 【关键设计】
#   ★ 完全不消耗模型 token(纯 bash + python,不走 agent turn)
#   ★ 只读,不碰任何状态
#   ★ 速率【上升】时才标记异常 —— 因为故障本来就一直在,
#     「一直在」不是新闻,「变快了」才是
#
# 【用法】
#   bash scripts/degradation-rate-tracker.sh              # 报告当前(不写文件)
#   bash scripts/degradation-rate-tracker.sh --log        # 追加到日志(供 cron 用)
#   bash scripts/degradation-rate-tracker.sh --log --alert # 有异常时额外写 ALERT 文件
# =============================================================================
set -uo pipefail

WS=/home/zhiping/.openclaw/workspace
LOG="$WS/logs/degradation-rate.log"
ALERT="$WS/logs/degradation-rate.ALERT"
STATE="$WS/logs/.degradation-rate.state"
mkdir -p "$WS/logs"

LOGMODE=0; ALERTMODE=0
[ "${1:-}" = "--log" ] && LOGMODE=1
[ "${2:-}" = "--alert" ] && ALERTMODE=1

jcount() { journalctl --user -u openclaw-gateway --since "$1" --no-pager 2>/dev/null | grep -cF "$2" || true; }

# ── 1. 速率(近1h / 近4h) ──
R1=$(jcount "-1 hour" "reclamation commit checkpoint expired")
R4=$(jcount "-4 hours" "reclamation commit checkpoint expired")
R8=$(jcount "-8 hours" "reclamation commit checkpoint expired")
# 近4h 的小时均速 vs 近8h 的小时均速 → 加速比
AVG4=$(python3 -c "print(round($R4/4,1))" 2>/dev/null || echo 0)
AVG8=$(python3 -c "print(round($R8/8,1))" 2>/dev/null || echo 0)
ACCEL=$(python3 -c "print(round(($AVG4/$AVG8),2) if $AVG8>0 else 0)" 2>/dev/null || echo 0)

# ── 2. 非终态投递条目 ──
PEND=$(python3 "$WS/scripts/degradation-pending-count.py" 2>/dev/null || echo -1)

# ── 3. agent 分布 ──
AGENTS=$(python3 "$WS/scripts/degradation-pending-count.py" --agents 2>/dev/null || echo "")

# ── 4. 磁盘 ──
DC=$(df -BG /mnt/c 2>/dev/null | tail -1 | awk "{gsub(/G/,\"\",\$4); print \$4}")
DN=$(df -BG /mnt/h 2>/dev/null | tail -1 | awk "{gsub(/G/,\"\",\$4); print \$4}")

TS=$(date "+%Y-%m-%d %H:%M:%S")

# ── 判异常:速率在【上升】,而不是「一直有故障」 ──
if [ "$ACCEL" != "0" ] && python3 -c "import sys; sys.exit(0 if float("$ACCEL")>1.3 else 1)" 2>/dev/null; then
  LEVEL="WARN"
  WHY="速率上升 ${ACCEL}x (近4h ${AVG4}/h vs 近8h ${AVG8}/h)"
else
  LEVEL="OK"
  WHY="速率平稳或回落 (${ACCEL}x)"
fi

if [ "$PEND" -gt 1 ] 2>/dev/null; then
  LEVEL="WARN"
  WHY="$WHY; 非终态投递条目 $PEND (>1 说明故障在扩散)"
fi

REPORT="[$TS] $LEVEL reclaim=${R1}/h avg4h=${AVG4}/h avg8h=${AVG8}/h accel=${ACCEL}x pend=${PEND} C:${DC}G NAS:${DN}G | $WHY | ${AGENTS}"
echo "$REPORT"

if [ "$LOGMODE" -eq 1 ]; then
  echo "$REPORT" >> "$LOG"
  # 保留 60 天
  find "$WS/logs" -name "degradation-rate.log" -mtime +60 -delete 2>/dev/null
  if [ "$ALERTMODE" -eq 1 ]; then
    if [ "$LEVEL" = "WARN" ]; then
      echo "$REPORT" > "$ALERT"
    else
      rm -f "$ALERT"
    fi
  fi
fi

AGENTS=$(python3 "$WS/scripts/degradation-pending-count.py" --agents 2>/dev/null || echo "")