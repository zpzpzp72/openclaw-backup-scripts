#!/usr/bin/env python3
"""给 session-health-checker 加投递队列根因检测(2026-12-03)。

背景: 症状是「agent X 报 SQLite session reclamation commit checkpoint expired」,
但真正的根因在 delivery_queue_entries 里:
  有一条 recovery_state=settlement_pending 的 entry, target=agent:X:main。
  它要结算就得 patch 目标 agent 的 session DB, 而该 agent 的 lease 已失效 → 拒绝;
  entry 于是永远 pending → 每 60 秒重试一次 → 持续刷错误。

合规: 不直接开活跃 state DB(AGENTS.md 明令)。
  先复制一份(含 -wal)到临时目录, 再只读打开副本。
"""
import os, shutil, sqlite3, tempfile

STATE_DB = os.path.expanduser("~/.openclaw/state/openclaw.sqlite")
TERMINAL = ("completed_permanent", "completed_bounded")


def pending_delivery_entries():
    """返回 (非终态 entry 列表, 错误说明)。用副本读,不碰活跃 DB。"""
    if not os.path.exists(STATE_DB):
        return [], "state DB 不存在"
    tmp = tempfile.mkdtemp(prefix="shc-state-")
    try:
        dst = os.path.join(tmp, "openclaw.sqlite")
        shutil.copy2(STATE_DB, dst)
        wal = STATE_DB + "-wal"
        if os.path.exists(wal):
            try:
                shutil.copy2(wal, dst + "-wal")
            except Exception:
                pass
        c = sqlite3.connect("file:" + dst + "?mode=ro", uri=True, timeout=10)
        try:
            rows = c.execute(
                "SELECT id, recovery_state, retry_count, session_key, channel, status, last_error"
                " FROM delivery_queue_entries WHERE recovery_state IS NOT NULL"
                " AND recovery_state NOT LIKE 'completed%'").fetchall()
        finally:
            c.close()
        out = []
        for r in rows:
            out.append({"id": str(r[0]), "state": str(r[1]), "retries": r[2],
                        "target": str(r[3] or ""), "channel": str(r[4] or ""),
                        "status": str(r[5] or ""), "error": str(r[6] or "")[:160]})
        return out, None
    except Exception as e:
        return [], str(e)[:160]
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    rows, err = pending_delivery_entries()
    if err:
        print("读取失败:", err)
    else:
        print("非终态 entry:", len(rows))
        for r in rows:
            print("  ", r)