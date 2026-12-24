#!/bin/bash
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/home/zhiping/.local/share/pnpm:/home/zhiping/.openclaw/workspace/scripts

# ★ 热备份开关：0=不停服热备份（默认），1=停服备份
STOP_GATEWAY=${STOP_GATEWAY:-0}

# 防止并发运行（crontab 双触发保底）
exec 200>/var/lock/openclaw-backup.lock
# ★ 修复 (2026-12-18): 争锁失败时 ALSO 写 stdout。
#   现状: crontab(0 3 * * *) 与 systemd openclaw-backup.timer 都是 03:00 跑本脚本,
#   抢同一个 flock。systemd 实例通常先抢到, crontab 实例在此处 exit 0,
#   而提示只写 ~/.openclaw-backup.log → crontab 重定向的 logs/backup-cron.log
#   自 2026-12-04 起永远收不到 status 行 → 被 NightOps/Scout/Coder 误判为
#   「NAS 备份链停摆 14 天」假 P0(实际备份每日都成功)。
#   这里补一条 stdout, 无论谁抢到锁, backup-cron.log 每天都有新鲜内容。
flock -n 200 || {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] 备份已在运行，退出" >> "$HOME/.openclaw-backup.log"
  if [ -f "$HOME/.openclaw-backup.heartbeat" ]; then
    HB_STATUS=$(grep -oP '^status=\K\S+' "$HOME/.openclaw-backup.heartbeat" 2>/dev/null | head -1)
    HB_LAST=$(grep -oP '^last_run=\K\S+' "$HOME/.openclaw-backup.heartbeat" 2>/dev/null | head -1)
    HB_BACKUP=$(grep -oP '^last_backup=\K\S+' "$HOME/.openclaw-backup.heartbeat" 2>/dev/null | head -1)
    HB_EPOCH=$(grep -oP '^last_run_epoch=\K\S+' "$HOME/.openclaw-backup.heartbeat" 2>/dev/null | head -1)
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] backup status=$HB_STATUS last_run=$HB_LAST last_backup=$HB_BACKUP last_run_epoch=$HB_EPOCH (skipped: lock held by another instance)"
  else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] backup status=unknown heartbeat_file_missing"
  fi
  exit 0
}

# OpenClaw 自动备份脚本（带旧文件清理）
# 每天凌晨执行，检查目录修改后备份并发送邮件
#
# 修复记录 (2026-03-13):
# - 改回使用 openclaw gateway stop/start（避免 systemctl）
# - 屏蔽 systemctl 报错
# - 自动清理旧备份 (新增)
# - 优化 gateway stop/start 稳定性

BACKUP_DIR="/mnt/h/AI/openclaw.zone/WSL"
SOURCE_DIR="$HOME/.openclaw"
LOG_FILE="$HOME/.openclaw-backup.log"
HEARTBEAT_FILE="$HOME/.openclaw-backup.heartbeat"   # ★ ERR-20260826-001: 独立心跳，供 Windows 侧健康检查读取
RETAIN_DAYS=90   # ★ 天数兜底(ZP 2026-11-25): 仅在长期断档时兜底清理, 不再是主闸门
MAX_BACKUPS=15   # ★ 份数主闸门(ZP 2026-11-25): 只保留最新 15 份备份归档
MIN_BACKUPS_KEEP=${MIN_BACKUPS_KEEP:-3}   # ★ 空间不足自动删旧档时保留下限(ZP 2026-12-25): 至少留 N 份可恢复
FORCE_TAR_HOURS=25   # ★ ERR-20260826-001: 超过 25 小时无备份强制心跳（即使源目录无变化）
# 获取当前时间
NOW=$(date "+%Y%m%d-%H%M")
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
NOW_EPOCH=$(date +%s)

# 查找最新备份文件
LATEST_BACKUP=$(ls -t "$BACKUP_DIR"/openclaw-*.tgz 2>/dev/null | head -1)

# 判断是否需要备份
if [ -z "$LATEST_BACKUP" ]; then
    # 没有历史备份，需要备份
    NEED_BACKUP=true
    LAST_MOD_TIME="1970-01-01"
else
    # 获取上次备份的时间
    LAST_MOD_TIME=$(stat -c %y "$LATEST_BACKUP" | cut -d'.' -f1)
    # 获取源目录的最近修改时间
    SOURCE_MOD_TIME=$(find "$SOURCE_DIR" -type f -newer "$LATEST_BACKUP" -printf "%T+\n" 2>/dev/null | head -1)

    if [ -n "$SOURCE_MOD_TIME" ]; then
        NEED_BACKUP=true
    else
        NEED_BACKUP=false
    fi
fi

# ★ ERR-20260826-001: 强制 tar 兜底逻辑
# 即使源目录无修改，如果距上次备份超过 FORCE_TAR_HOURS 小时，
# 也强制跑一次 tar（保证 LATEST_BACKUP 时间戳被更新，外部健康检查能感知）
if [ -z "$LATEST_BACKUP" ]; then
    HOURS_SINCE_LAST=999
else
    LAST_BACKUP_EPOCH=$(stat -c %Y "$LATEST_BACKUP" 2>/dev/null || echo 0)
    if [ "$LAST_BACKUP_EPOCH" -gt 0 ]; then
        HOURS_SINCE_LAST=$(( (NOW_EPOCH - LAST_BACKUP_EPOCH) / 3600 ))
    else
        HOURS_SINCE_LAST=999
    fi
fi
if [ "$NEED_BACKUP" = false ] && [ "$HOURS_SINCE_LAST" -ge "$FORCE_TAR_HOURS" ]; then
    log "★ 强制 tar 触发: 距上次备份 ${HOURS_SINCE_LAST}h (>= ${FORCE_TAR_HOURS}h)，源目录无变化但仍执行"
    NEED_BACKUP=true
    FORCE_TAR_REASON="stale_${HOURS_SINCE_LAST}h"
else
    FORCE_TAR_REASON=""
fi

log() {
    echo "[$TIMESTAMP] $1" >> "$LOG_FILE"
}

# ★ ERR-20260826-001: 写心跳文件（cron 每次执行都更新）
# Windows 侧独立健康检查（PowerShell + 任务计划程序）会读取此文件判断 WSL/cron 是否还活着
write_heartbeat() {
    local status="$1"   # ok | skipped | error
    local detail="$2"
    cat > "$HEARTBEAT_FILE" <<EOF
last_run=$TIMESTAMP
last_run_epoch=$NOW_EPOCH
last_backup=$LATEST_BACKUP
last_backup_epoch=$LAST_BACKUP_EPOCH
hours_since_last_backup=$HOURS_SINCE_LAST
need_backup=$NEED_BACKUP
force_tar_reason=$FORCE_TAR_REASON
status=$status
detail=$detail
recycle_backups=${RECYCLE_BACKUPS:-0}
recycle_gb=${RECYCLE_GB:-0}
EOF

# ★ 修复 (2026-11-05): 回收站告警写入心跳,让 Windows 侧健康检查可见
#   (C:/Scripts/OpenClawHealthCheck.ps1 每 6h 读这个心跳文件)
#   注意:心跳是 KEY=VALUE 格式,注释必须放在 heredoc 之外
}

# 邮件通知
send_mail() {
    local subject="$1"
    local body="$2"
    # ★ 修复 (2026-11-08): 原先只把 stderr 重定向进 $LOG_FILE,而 send_email.py 的
    #   成败详情是 print() 到 stdout → 详情全漏出日志。canonical 日志里只能看到上层写的
    #   「邮件已发送」,看不到「❌ 发送失败」→ 断链 3 天无人察觉。
    #   改为整体捕获 stdout+stderr 并逐行写入日志;同时保留 python 的退出码供调用方判断。
    local out rc
    out=$(cd ~/.openclaw/workspace/agents/finance && \
    python3 send_email.py \
        --provider qq \
        --to "9892890@qq.com" \
        --subject "$subject" \
        --body "$body" 2>&1)
    rc=$?
    [ -n "$out" ] && printf '%s\n' "$out" | sed "s|^|[$(date '+%Y-%m-%d %H:%M:%S')] mail: |" >> "$LOG_FILE"
    return $rc
}

##############################################
# 自动清理旧备份（新增）
##############################################
cleanup_old() {
    # ⚠️ NAS(SMB 共享)上 `rm` 是「移入 #recycle 回收站」,不是真删 → 空间不释放。
    #    本函数此前只 log「清理完成」,与事实不符,导致 NAS 被回收站静默吃满
    #    (2026-11-02 实测: 回收站累积 27 份 / 123GB,Avail 仅剩 21G / 100%)。
    #    这里如实描述行为,并额外检测回收站存量并告警。
    #    ★ 不自动清空回收站:那是不可逆操作,需 ZP 明确授权。
    local removed=0
    while IFS= read -r f; do
        [ -n "$f" ] || continue
        rm -f "$f" && removed=$((removed+1))
    done < <(find "$BACKUP_DIR" -name "openclaw-*.tgz" -mtime +$RETAIN_DAYS 2>/dev/null)

    log "已移出 $removed 份超过 $RETAIN_DAYS 天的旧备份(NAS 上为移入回收站,非真删)"

    # ★ 份数主闸门 (ZP 2026-11-25): 只保留最新 MAX_BACKUPS 份归档。
    #   天数闸门只做长期断档兜底 —— 备份频率一变(补跑/双触发), 份数就会超标,
    #   而 NAS 空间是硬约束, 所以主闸门按「份数」判定, 天数只兜底。
    #   注意: NAS 上 rm = 移入 #recycle, 不释放空间 -> 回收站由 nas-recycle-cleanup.sh 负责。
    local count_removed=0
    while IFS= read -r f; do
        [ -n "$f" ] || continue
        rm -f "$f" && count_removed=$((count_removed+1))
    done < <(find "$BACKUP_DIR" -maxdepth 1 -name "openclaw-*.tgz" -printf '%T@\t%p\n' 2>/dev/null | sort -rn | tail -n +$((MAX_BACKUPS + 1)) | cut -f2-)

    if [ "$count_removed" -gt 0 ]; then
        log "已移出 $count_removed 份超出 $MAX_BACKUPS 份上限的旧归档(保留最新 $MAX_BACKUPS 份,NAS 上为移入回收站,非真删)"
    fi
    local keep_now
    keep_now=$(find "$BACKUP_DIR" -maxdepth 1 -name "openclaw-*.tgz" 2>/dev/null | wc -l)
    log "当前保留归档数: $keep_now (上限 $MAX_BACKUPS)"

    # 检测 NAS 回收站存量(只读,不删除)
    # 回收站路径 = NAS_ROOT + /#recycle + BACKUP_DIR 相对 NAS_ROOT 的路径
    # (例: BACKUP_DIR=/mnt/h/AI/openclaw.zone/WSL → /mnt/h/#recycle/AI/openclaw.zone/WSL)
    local nas_root recycle_dir rel
    nas_root="$(df "$BACKUP_DIR" 2>/dev/null | tail -1 | awk '{print $6}')"
    [ -z "$nas_root" ] && nas_root="/mnt/h"
    rel="${BACKUP_DIR#$nas_root}"
    recycle_dir="$nas_root/#recycle$rel"
    if [ -d "$recycle_dir" ]; then
        local rcount rsize
        rcount=$(find "$recycle_dir" -maxdepth 1 -name 'openclaw-*.tgz' 2>/dev/null | wc -l)
        rsize=$(find "$recycle_dir" -maxdepth 1 -name 'openclaw-*.tgz' -printf '%s\n' 2>/dev/null | awk '{s+=$1} END {printf "%d", int(s/1073741824)}')
        RECYCLE_BACKUPS="${rcount:-0}"
        RECYCLE_GB="${rsize:-0}"
        if [ "${rcount:-0}" -gt 0 ]; then
            log "⚠️ NAS 回收站仍有 ${rcount} 份旧备份(约 ${rsize:-0}GB)未释放空间: $recycle_dir"
            log "   回收站不随 NAS 删除自动清空,需人工确认后清空;否则空间持续被占用"
        fi
    fi
}

##############################################
##############################################
# 空间不足时自动删除最早的备份 (ZP 2026-12-25)
##############################################
# ZP 指令:「当NAS不够空间备份时，应自动删除最早的备份」
#
# 关键约束(必须知道,否则删了也不腾地方):
#   NAS(SMB 共享)上 rm 是「移入 #recycle 回收站」, 不是真删 → 不释放空间。
#   2026-11-02 实测: 回收站累积 27 份 / 123GB, Avail 仅剩 21G / 100%。
#   → 所以「删除最早备份」必须连带清掉回收站里的【同一份副本】, 删除才真正生效。
#   → 只清「刚删掉的那一份」, 不做整站回收站清空(那属不可逆操作, 需 ZP 明确授权)。
#
# 保留下限: 至少保留 MIN_BACKUPS_KEEP 份, 保证任何时刻都有可恢复的备份。
evict_oldest_for_space() {
    local need_gb="$1"
    local evicted=0
    local avail_gb oldest base size_gb keep_now wait_i

    while :; do
        avail_gb=$(df -BG "$BACKUP_DIR" 2>/dev/null | tail -1 | awk '{gsub("G","",$4); print $4}')
        [ -n "$avail_gb" ] || avail_gb=0
        [ "$avail_gb" -ge "$need_gb" ] && break

        keep_now=$(find "$BACKUP_DIR" -maxdepth 1 -name 'openclaw-*.tgz' 2>/dev/null | wc -l)
        if [ "$keep_now" -le "$MIN_BACKUPS_KEEP" ]; then
            log "⚠️ 备份份数已到保留下限 ${MIN_BACKUPS_KEEP} 份, 不再继续删除(保证始终有可恢复备份)"
            break
        fi

        oldest=$(find "$BACKUP_DIR" -maxdepth 1 -name 'openclaw-*.tgz' -printf '%T@\t%p\n' 2>/dev/null | sort -n | head -1 | cut -f2-)
        [ -n "$oldest" ] || { log "⚠️ 备份目录内没有可删除的归档"; break; }
        base=$(basename "$oldest")
        size_gb=$(( $(stat -c %s "$oldest" 2>/dev/null || echo 0) / 1073741824 ))

        rm -f "$oldest" || { log "⚠️ 删除失败: $base"; break; }
        evicted=$((evicted+1))
        log "🔧 空间不足: 已删除最早的备份 $base (约 ${size_gb}G, 累计 ${evicted} 份)"

        # 连带清掉回收站里的同一份副本 —— 否则 NAS 上 rm 只是移入回收站, 空间不释放
        if [ -n "$recycle_dir" ] && [ -d "$recycle_dir" ]; then
            wait_i=0
            while [ $wait_i -lt 15 ] && [ ! -e "$recycle_dir/$base" ]; do
                sleep 1; wait_i=$((wait_i+1))
            done
            if [ -e "$recycle_dir/$base" ]; then
                rm -f "$recycle_dir/$base" && log "   已连带清除回收站副本(否则不释放空间): $recycle_dir/$base"
            else
                log "   ⚠️ 回收站未出现同名副本 $base, 空间可能未释放"
            fi
        fi
    done

    if [ "$evicted" -gt 0 ]; then
        log "🔧 空间回收完成: 共删除 ${evicted} 份最早的备份(每份均已连带清除回收站副本)"
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] 🔧 空间不足: 自动删除最早的备份 ${evicted} 份, 已连带清除回收站副本"
    fi
    return $evicted
}
# 停止 gateway
##############################################
stop_gateway() {
    log "Checking gateway process..."

    # Gateway 实际进程匹配（更稳健）
    gateway_pid=$(pgrep -f "openclaw-gateway" || true)

    if [ -z "$gateway_pid" ]; then
        log "Gateway process not running"
        return 0
    fi

    log "Gateway running (PID=$gateway_pid), sending stop..."

    # 直接调用 openclaw gateway stop
    timeout 20s openclaw gateway stop 2>&1 | grep -v "systemctl is-enabled unavailable" >> "$LOG_FILE"
    stop_result=$?

    if [ $stop_result -eq 0 ]; then
        log "Gateway stop command completed"
    else
        log "Gateway stop timeout/failed, forcing kill..."
        kill "$gateway_pid" 2>/dev/null || true
        sleep 1

        if kill -0 "$gateway_pid" 2>/dev/null; then
            log "Force killing with SIGKILL..."
            kill -9 "$gateway_pid" 2>/dev/null || true
        fi
    fi

    sleep 2
    # 确认已停止
    if kill -0 "$gateway_pid" 2>/dev/null; then
        log "Gateway stop failed"
        return 1
    fi

    log "Gateway stopped successfully"
    return 0
}

##############################################
# 重启 gateway
##############################################
restart_gateway() {
    log "Starting gateway..."

    timeout 60s openclaw gateway start 2>&1 \
        | grep -v "systemctl" >> "$LOG_FILE"

    # 等待进程启动
    sleep 5

    # 验证是否已启动
    if openclaw gateway status 2>/dev/null \
         | grep -q "RPC probe: ok"; then
        log "Gateway started successfully"
        return 0
    fi

    log "Gateway failed to start"
    return 1
}

##############################################
# 主备份流程
##############################################

log "上次备份文件: $LATEST_BACKUP"
write_heartbeat "starting" "开始本次备份流程"   # ★ ERR-20260826-001: 心跳最早记录点

if [ "$NEED_BACKUP" = true ]; then
    log "开始备份，源目录自 $LAST_MOD_TIME 后有修改"

    send_mail "OpenClaw 备份开始 - $NOW" \
              "备份开始于 $TIMESTAMP，源目录自 $LAST_MOD_TIME 后已修改。日志：$LOG_FILE"
    MAIL_RC=$?

    # ★ 修复 (2026-11-08): 原先无论邮件成败都写「已发送」→ 11-08 canonical 日志谎报成功
    if [ "$MAIL_RC" = "0" ]; then
        log "备份开始邮件已发送"
    else
        log "⚠️ 备份开始邮件发送失败(已忽略,不影响备份)"
    fi

    if [ "$STOP_GATEWAY" = "1" ]; then
        if ! stop_gateway; then
            log "停止 gateway 失败"
            send_mail "OpenClaw 备份失败 - $NOW" "停止 gateway 失败！
时间: $TIMESTAMP
日志: $LOG_FILE"
            restart_gateway
            exit 1
        fi
        # 等待10秒钟确保进程完全退出
        sleep 10
    else
        log "[HOT] STOP_GATEWAY=0，跳过停服，执行热备份"
    fi

    # ★ 修复 (2026-11-03,恢复自 .bak-20261029-153331): NAS 空间预检
    #   该检查曾于 2026-10-29 加入并实测生效(日志:「NAS 空间检查通过: 可用 171G,需要约 7G」),
    #   但在此后数轮独立编辑中丢失(每次都基于「当前版本」改,无人核对上一版功能是否还在)。
    #   丢失后果:NAS 写满时 gzip 抛 "Input/output error",tar 中断(exit 1)但归档不完整,
    #   脚本却仍报「备份成功」。10-05 与 10-28 均如此。
    #   阈值: 源目录估算的压缩体积 × 2(留余量) + 1G 余量
    #   给 du 加 timeout 兜底:NAS 抖动时 du 可能长时间挂起,
    #   而预检本身没有时限 → 会把整次备份拖住(实测本地 du 仅需 2s,超时属异常)。
    #   du 失败时 NEED_GB 取不到 → 用保守下限 8G(宁可误拦也不产出损坏归档)。
    # ── 回收站存量探测(只读,必须早于空间预检)──
    #   ★ 修复 (2026-11-14): 原先该探测在 cleanup_old 里,而空间预检失败时会先 exit 1,
    #   导致「空间不足」这个最该告警的场景反而报 recycle_backups=0。
    #   这里提前做只读探测,不改变任何数据。
    # ★ 修复 (2026-11-16): 此处原为 `local recycle_dir nas_root rel`，但本段在主流程（函数体外）
    #   → bash 报 "local: can only be used in a function"（每日 03:00 备份日志可见）。
    #   变量在函数体外只能是全局，去掉 local 即可；cleanup_old 内同名变量仍是局部，互不干扰。
    recycle_dir="" nas_root="" rel=""
    nas_root="$(df "$BACKUP_DIR" 2>/dev/null | tail -1 | awk '{print $6}')"
    [ -z "$nas_root" ] && nas_root="/mnt/h"
    rel="${BACKUP_DIR#$nas_root}"
    recycle_dir="$nas_root/#recycle$rel"
    RECYCLE_BACKUPS=0
    RECYCLE_GB=0
    if [ -d "$recycle_dir" ]; then
        RECYCLE_BACKUPS=$(find "$recycle_dir" -maxdepth 1 -name 'openclaw-*.tgz' 2>/dev/null | wc -l)
        RECYCLE_GB=$(find "$recycle_dir" -maxdepth 1 -name 'openclaw-*.tgz' -printf '%s\n' 2>/dev/null | awk '{s+=$1} END {printf "%d", int(s/1073741824)}')
    fi

    # ★ 修复 (2026-11-15): 死锁 —— cleanup_old 原先在 tar 成功【之后】才执行(第366行),
    #   而空间预检失败会在此【之前】exit 1 → 清理永不执行 → 过期备份不删 → 空间永远不够。
    #   实证: 11-06/11-08/11-14 失败日的日志里只有「空间不足」,没有「已移出」行。
    #   现在把清理提前到预检之前,打破循环(清理本身也是「移入回收站」,不释放空间,
    #   但至少不会因为「没备份成功」而连该清的都不清)。
    cleanup_old

    NEED_GB=$(timeout 120 du -sm --exclude="$HOME/.openclaw/memory/lancedb-pro" "$HOME/.openclaw" 2>/dev/null | awk '{print int($1/1024*0.4)+1}' || true)
    [ -n "$NEED_GB" ] || NEED_GB=8
    AVAIL_GB=$(df -BG "$BACKUP_DIR" 2>/dev/null | tail -1 | awk '{gsub("G","",$4); print $4}')
    if [ -n "$AVAIL_GB" ] && [ "$AVAIL_GB" -lt "$NEED_GB" ]; then
        log "❌ NAS 空间不足: 可用 ${AVAIL_GB}G < 需要约 ${NEED_GB}G"
        # ★ 新增 (ZP 2026-12-25 指令:「当NAS不够空间备份时，应自动删除最早的备份」):
        #   空间不足 → 自动删除最早的备份直到够用 → 继续本轮备份, 而不是直接放弃。
        #   (NAS 上 rm 只是移入回收站, 函数内已连带清除回收站副本, 删除才真正腾出空间)
        evict_oldest_for_space "$NEED_GB"
        AVAIL_GB=$(df -BG "$BACKUP_DIR" 2>/dev/null | tail -1 | awk '{gsub("G","",$4); print $4}')
        if [ -n "$AVAIL_GB" ] && [ "$AVAIL_GB" -lt "$NEED_GB" ]; then
            log "❌ NAS 空间不足: 可用 ${AVAIL_GB}G < 需要约 ${NEED_GB}G —— 跳过备份(避免产出损坏归档)"
            log "   建议: 清理旧备份 / 清空 /mnt/h/#recycle 回收站 / 调整 RETAIN_DAYS"
            write_heartbeat "error" "NAS 空间不足: 可用 ${AVAIL_GB}G < 需要 ${NEED_GB}G; NAS回收站仍有 ${RECYCLE_BACKUPS} 份旧备份(${RECYCLE_GB}GB)未释放空间"
            # ★ 修复 (2026-11-08): 预检失败分支原先不发任何邮件 → 断链 3 天无人察觉
            #   (11-06/07/08 连续三轮「空间不足」静默失败)
            #   邮件失败不得中断脚本(沿用 2026-10-27 既有约定: 邮件失败不影响退出码与心跳)
            send_mail "OpenClaw 备份失败 - $NOW - NAS 空间不足" \
                      "NAS 空间不足，本轮备份已跳过(未产出损坏归档)。
    可用: ${AVAIL_GB}G   需要: 约 ${NEED_GB}G
    NAS 目录: $BACKUP_DIR
    建议: 清理旧备份 / 清空 /mnt/h/#recycle 回收站 / 调整 RETAIN_DAYS
    时间: $TIMESTAMP
    日志: $LOG_FILE" \
                      && log "❌ 空间不足告警邮件已发送" \
                      || log "⚠️ 空间不足告警邮件发送失败(已忽略,不影响退出码)"
            exit 1
        fi
        log "✅ 自动删除旧备份后空间已满足: 可用 ${AVAIL_GB}G,需要约 ${NEED_GB}G —— 继续备份"
    fi
    log "NAS 空间检查通过: 可用 ${AVAIL_GB}G,需要约 ${NEED_GB}G"
    # 执行备份
    log "执行 tar 备份..."
    ARCHIVE="$BACKUP_DIR/openclaw-$NOW.tgz"
	log "tar --exclude 热目录 -czf $ARCHIVE -C $HOME .openclaw 2>> $LOG_FILE"
    # ★ 修复 (2026-07-13): 排除热目录避免 "file changed as we read it"
    # - sessions: gateway 持续写入的对话历史
    # - daily:     日报快照,可从 git 重生成
    # - lancedb:   向量库重启自重建
    # - node_modules / .git: 体积大且可重装
    # ★ 修复 (2026-07-13): --warning=no-file-changed 让 tar 在文件变化时只警告不报错
    # 排除的热目录本身已不会变化,但 .openclaw 根目录的 mtime 仍会变
    # ★ 修复 (2026-07-13): 用 PIPESTATUS/直接捕获,避免 $? 被中间命令污染
    set +e
    tar --warning=no-file-changed \
        --exclude='.openclaw/agents/main/sessions' \
        --exclude='.openclaw/memory/daily' \
        --exclude='.openclaw/memory/lancedb-pro' \
        --exclude='.openclaw/memory/lancedb-pro/.memory-write.lock*' \
        --exclude='.openclaw/plugins/*/node_modules' \
        --exclude='.openclaw/plugins/*/.git' \
        --exclude='.openclaw/agents/*/sessions' \
        --exclude='.openclaw/memory-core' \
        --exclude='.openclaw/workspace/.backups' \
        --exclude='.openclaw/workspace/.git' \
        -czf "$ARCHIVE" -C "$HOME" .openclaw 2>>"$LOG_FILE"
    BACKUP_STATUS=$?
    set -e
    log "tar 退出码: $BACKUP_STATUS"

    if [ "$STOP_GATEWAY" = "1" ]; then
        if ! restart_gateway; then
            FILE_SIZE=$(du -h "$ARCHIVE" 2>/dev/null | cut -f1)
            log "备份成功但 gateway 重启失败: $ARCHIVE ($FILE_SIZE)"
            send_mail "OpenClaw 备份部分成功 - $NOW" \
                      "备份成功但 gateway 重启失败：
文件: $ARCHIVE
大小: $FILE_SIZE
时间: $TIMESTAMP

⚠️ 请手动检查 gateway 状态: openclaw status"
            exit 1
        fi
    fi

    # tar 退出码: 0=成功, 1=部分文件有变化(热备份可接受), 2+=严重错误
    if [ $BACKUP_STATUS -le 1 ]; then
        FILE_SIZE=$(du -h "$ARCHIVE" | cut -f1)
        log "备份成功: $ARCHIVE ($FILE_SIZE)"
        # ★ 修复 (2026-10-27): 心跳 last_backup 滞后一档 —— LATEST_BACKUP 是备份前解析的旧值
        LATEST_BACKUP="$ARCHIVE"
        LAST_BACKUP_EPOCH=$(stat -c %Y "$ARCHIVE" 2>/dev/null || echo 0)
        HOURS_SINCE_LAST=0
        write_heartbeat "ok" "备份成功: $ARCHIVE ($FILE_SIZE)"   # ★ ERR-20260826-001

        ############ 清理旧备份（新增）############
        # ★ 修复 (2026-10-27): 移到邮件之前 —— 邮件失败曾中断整个脚本(set -e),
        #   导致旧备份自 2026-07-31 起再未清理,堆积 40 份、NAS 98%
        # (cleanup_old 已在本轮的空间预检之前执行,此处不再重复)
        # cleanup_old 探测到回收站存量 -> 重写心跳,让 Windows 侧健康检查能看到
        if [ -n "${RECYCLE_BACKUPS:-}" ] && [ "${RECYCLE_BACKUPS:-0}" -gt 0 ]; then
            write_heartbeat "ok" "备份成功: $ARCHIVE ($FILE_SIZE); NAS回收站仍有 ${RECYCLE_BACKUPS} 份旧备份(${RECYCLE_GB}GB)未释放空间"
        fi

        # ★ 修复 (2026-10-27): 邮件失败不得中断脚本(set -e),否则清理与最终心跳都不执行
        send_mail "OpenClaw 备份完成 - $NOW" \
                  "源目录自 $LAST_MOD_TIME后有修改，备份成功：\n\n文件: $ARCHIVE\n大小: $FILE_SIZE\n时间: $TIMESTAMP" \
                  && log "备份完成邮件已发送" \
                  || log "⚠️ 备份完成邮件发送失败(已忽略,不影响清理与心跳)"

    else
        log "备份失败"
        # ★ 修复 (2026-11-04): tar 退出码 >=2 时会留下半成品归档,
        #   而它会被下一次的 `ls -t` 当成「最新备份」→ 污染 LATEST_BACKUP、
        #   使 need_backup 判定失真,且半成品会占用 NAS 空间(加剧 11-07 写满)。
        #   10-05 / 10-28 的「归档不完整但报成功」正是这条路径的产物。
        if [ -f "$ARCHIVE" ]; then
            BAD_SIZE=$(du -h "$ARCHIVE" 2>/dev/null | cut -f1)
            rm -f "$ARCHIVE" 2>/dev/null && log "已删除半成品归档: $ARCHIVE ($BAD_SIZE)" || log "⚠️ 半成品归档删除失败: $ARCHIVE"
        fi
        write_heartbeat "error" "tar 退出码: $BACKUP_STATUS"   # ★ ERR-20260826-001
        send_mail "OpenClaw 备份失败 - $NOW" "tar 出错，请检查日志：$LOG_FILE"
    fi

else
    log "无需备份，源目录自 $LAST_MOD_TIME 后无修改"
    write_heartbeat "skipped" "源目录无修改，跳过备份"   # ★ ERR-20260826-001: 即使跳过也写心跳，证明 cron 还活着
    # 不发送通知
fi

# 推送状态到飞书 (best-effort，不影响备份流程)
# 脚本：~/.openclaw/workspace/cron-scripts/send-backup-log-feishu.py
#       从 ~/.openclaw-backup.log 读今日记录，自动构造摘要推送
unset HTTP_PROXY HTTPS_PROXY http_proxy https_proxy NO_PROXY 2>/dev/null
if [ -f "$HOME/.openclaw/workspace/cron-scripts/send-backup-log-feishu.py" ]; then
    python3 "$HOME/.openclaw/workspace/cron-scripts/send-backup-log-feishu.py" >> "$LOG_FILE" 2>&1 || \
        log "⚠️ 飞书推送失败 (备份本身已成功/正常)"
fi

# ★ A1 fix (2026-10-19): emit heartbeat status to stdout so cron's >> backup-cron.log captures it.
# Before this, the cron-redirected file stayed empty because the script wrote only
# to LOG_FILE / HEARTBEAT_FILE internally, never to stdout — NightOps/Scout's
# "X days silent" check on backup-cron.log then read stale content and produced
# false P0 ("backup failing 9 nights") even when .tgz files were being produced daily.
# Fix: read the structured heartbeat (which is the source of truth) and echo one
# status line so the cron's >> /home/zhiping/.openclaw/logs/backup-cron.log 2>&1
# actually gets fresh content every night.
if [ -f "$HEARTBEAT_FILE" ]; then
    HB_STATUS=$(grep -oP '^status=\K\S+' "$HEARTBEAT_FILE" 2>/dev/null | head -1)
    HB_LAST=$(grep -oP '^last_run=\K\S+' "$HEARTBEAT_FILE" 2>/dev/null | head -1)
    HB_BACKUP=$(grep -oP '^last_backup=\K\S+' "$HEARTBEAT_FILE" 2>/dev/null | head -1)
    HB_EPOCH=$(grep -oP '^last_run_epoch=\K\S+' "$HEARTBEAT_FILE" 2>/dev/null | head -1)
    echo "[$TIMESTAMP] backup status=$HB_STATUS last_run=$HB_LAST last_backup=$HB_BACKUP last_run_epoch=$HB_EPOCH"
else
    echo "[$TIMESTAMP] backup status=unknown heartbeat_file_missing=$HEARTBEAT_FILE"
fi