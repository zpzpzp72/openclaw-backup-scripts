#!/usr/bin/env python3
"""degradation-rate-tracker 的辅助(只读)。

用法:
  degradation-pending-count.py          → 打印非终态投递条目数
  degradation-pending-count.py --agents → 打印 agent 错误分布(读 journalctl)
"""
import os
import subprocess
import sqlite3
import sys
import collections

def count_pending():
    p = os.path.expanduser("~/.openclaw/state/openclaw.sqlite")
    try:
        c = sqlite3.connect("file:" + p + "?mode=ro", uri=True, timeout=8)
        n = c.execute(
            "SELECT COUNT(*) FROM delivery_queue_entries "
            "WHERE recovery_state NOT LIKE 'completed%'"
        ).fetchone()[0]
        c.close()
        return int(n)
    except Exception as e:
        print(f"# read failed: {e}", file=sys.stderr)
        return -1

def agent_distribution(hours=4):
    """统计近 N 小时各 agent 的 reclaim 错误数。"""
    try:
        out = subprocess.run(
            ["journalctl", "--user", "-u", "openclaw-gateway",
             "--since", f"-{hours} hours", "--no-pager"],
            capture_output=True, text=True, timeout=240)
    except Exception as e:
        print(f"# journalctl failed: {e}", file=sys.stderr)
        return ""
    import re
    cnt = collections.Counter(re.findall(r"Agent ([a-z]+) ", out.stdout))
    return " ".join(f"{a}:{n}" for a, n in cnt.most_common())

if __name__ == "__main__":
    if "--agents" in sys.argv:
        print(agent_distribution())
    else:
        print(count_pending())