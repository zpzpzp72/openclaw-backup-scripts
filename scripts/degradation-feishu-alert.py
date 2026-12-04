#!/usr/bin/env python3
"""飞书告警:底层故障速率恶化时推送。

设计要点(源自 v52 第四十九条:兜底会掩盖故障的恶化):
  - 只看【底层原始速率】,不看 job 状态(job status 全 ok 也会掩盖底层故障)
  - 只在【状态变化】时推送,不刷屏
  - 恶化判定:速率上升 >30%,或非终态投递条目 >1
  - 恢复时也推一条(让你知道止住了)
  - 不消耗任何模型 token(直接调 Feishu API)

用法:
  degradation-feishu-alert.py            # 检查并按需推送
  degradation-feishu-alert.py --dry-run  # 只打印不推送

凭据: ~/.openclaw/feishu-cred.env (FEISHU_APP_ID / FEISHU_APP_SECRET)
      由 crontab 用 `.` 前缀加载;找不到则回退到环境变量。
"""
import json
import os
import subprocess
import sys
import time
import urllib.request

WS = "/home/zhiping/.openclaw/workspace"
TRACKER = WS + "/scripts/degradation-rate-tracker.sh"
STATE = WS + "/logs/.degradation-alert.state"
CRED = os.path.expanduser("~/.openclaw/feishu-cred.env")

ACCEL_THRESHOLD = 1.3   # 速率上升超过 30% 才算恶化
PEND_THRESHOLD = 1      # 非终态投递条目 >1 说明在扩散


def load_creds():
    if os.path.exists(CRED):
        for line in open(CRED, errors="ignore"):
            line = line.strip()
            if line.startswith("export "):
                line = line[7:]
            if "=" in line and not line.startswith("#"):
                k, v = line.split("=", 1)
                os.environ.setdefault(k.strip(), v.strip().strip(chr(39)).strip(chr(34)))
    return os.environ.get("FEISHU_APP_ID"), os.environ.get("FEISHU_APP_SECRET")


def get_token(app_id, app_secret):
    req = urllib.request.Request(
        "https://open.feishu.cn/open-apis/auth/v3/tenant_access_token/internal",
        data=json.dumps({"app_id": app_id, "app_secret": app_secret}).encode(),
        headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=15) as resp:
        return json.load(resp).get("tenant_access_token")


def chat_id():
    cfg = json.load(open(os.path.expanduser("~/.openclaw/openclaw.json")))
    f = cfg.get("channels", {}).get("feishu") or {}
    ids = f.get("groupAllowFrom") or []
    return ids[0] if ids else None


def send(token, cid, text):
    url = "https://open.feishu.cn/open-apis/im/v1/messages?receive_id_type=chat_id"
    body = {"receive_id": cid, "msg_type": "text",
            "content": json.dumps({"text": text}, ensure_ascii=False)}
    req = urllib.request.Request(url, data=json.dumps(body).encode(),
                                 headers={"Content-Type": "application/json",
                                          "Authorization": "Bearer " + token})
    with urllib.request.urlopen(req, timeout=20) as resp:
        return json.load(resp).get("code", 0) == 0


def parse_tracker(out):
    """从 tracker 输出里取关键字段。"""
    d = {}
    try:
        lines = [l for l in out.splitlines() if l.strip().startswith("[")]
        if not lines:
            return d
        body = lines[-1].split("]", 1)[1].strip()
        for tok in body.replace("|", " ").split():
            if "=" not in tok:
                continue
            k, v = tok.split("=", 1)
            k = k.rstrip("/h").rstrip("/s")
            v = v.rstrip("x")
            if k == "C":
                d["C"] = v.rstrip("G")
            elif k == "NAS":
                d["NAS"] = v.rstrip("G")
            elif k in ("accel", "pend", "reclaim"):
                d[k] = v
        # tracker 的磁盘字段是 C:14G / NAS:81G 这种「键:值」格式
        for part in body.split():
            if part.startswith("C:") and part[2:].rstrip("G").isdigit():
                d["C"] = part[2:].rstrip("G")
            elif part.startswith("NAS:") and part[4:].rstrip("G").isdigit():
                d["NAS"] = part[4:].rstrip("G")
    except Exception as e:
        print("# parse failed: " + str(e), file=sys.stderr)
    return d


def main():
    dry = "--dry-run" in sys.argv
    r = subprocess.run(["bash", TRACKER], capture_output=True, text=True, timeout=280)
    out = r.stdout.strip()
    print(out)
    d = parse_tracker(out)
    if not d.get("accel"):
        print("# 解析失败,跳过")
        return 0
    accel = float(d.get("accel", 0))
    pend = int(d.get("pend", -1))

    prev = {}
    if os.path.exists(STATE):
        try:
            prev = json.load(open(STATE))
        except Exception:
            prev = {}

    worsening = (accel > ACCEL_THRESHOLD) or (pend > PEND_THRESHOLD)
    was = bool(prev.get("worsening"))

    if not prev:
        # 首次运行没有对比基准 —— 只记录基线,不推送
        print("# 首次运行,记录基线,暂不推送(accel=" + str(accel) + "x)")
        if not dry:
            os.makedirs(os.path.dirname(STATE), exist_ok=True)
            with open(STATE, "w") as f:
                json.dump({"accel": accel, "pend": pend, "worsening": worsening,
                           "ts": time.strftime("%Y-%m-%d %H:%M:%S")}, f)
        return 0
    if worsening == was:
        print("# 状态未变(worsening=" + str(worsening) + "),不推送")
        return 0

    level = "⚠️ 故障恶化" if worsening else "✅ 故障恢复"
    lines = [
        level, "",
        "底层 reclaim 错误速率: " + d.get("reclaim", "?") + "/小时",
        "加速比(近4h vs 近8h): " + str(accel) + "x",
        "非终态投递条目: " + str(pend),
        "C 盘可用: " + d.get("C", "?") + "G | NAS 可用: " + d.get("NAS", "?") + "G",
        "",
        "提示: 兜底让 status 看起来正常,但底层故障在跑。",
        "修复 = bash " + WS + "/scripts/ops-repair.sh --execute (需 Owner 在自己终端跑)",
    ]
    text = chr(10).join(lines)

    if dry:
        print("# DRY RUN, 将推送:")
        print(text)
        return 0

    app_id, app_secret = load_creds()
    cid = chat_id()
    if not all([app_id, app_secret, cid]):
        print("# 凭据或 chat_id 缺失,跳过推送", file=sys.stderr)
        return 0
    try:
        tok = get_token(app_id, app_secret)
        ok = send(tok, cid, text)
        print("# 推送 " + ("成功" if ok else "失败"))
    except Exception as e:
        print("# 推送异常: " + str(e), file=sys.stderr)
        return 0

    os.makedirs(os.path.dirname(STATE), exist_ok=True)
    with open(STATE, "w") as f:
        json.dump({"accel": accel, "pend": pend, "worsening": worsening,
                   "ts": time.strftime("%Y-%m-%d %H:%M:%S")}, f)
    return 0


if __name__ == "__main__":
    sys.exit(main())