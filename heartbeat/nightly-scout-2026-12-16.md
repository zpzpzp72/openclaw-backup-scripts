# 夜间 Scout 报告 · 2026-12-16（执行于 00:30–00:50 CST）

采集窗口：2026-12-15 14:00 → 2026-12-16 00:50｜Scopes：AI / Agents / MCP

## ⚠️ 本窗：趋势扫描被外网出口故障阻断

- **现象**：arXiv / GitHub / OpenAI RSS / HN / The Decoder / Google AI blog 全部不可达。
  - WSL 直连：TCP 可建，但 TLS 握手 `SSL_ERROR_SYSCALL`（~1s 失败）；国内站点（baidu、api.deepseek）正常。
  - `172.18.160.1:25017` 代理：绝大多数 `000`，仅偶发 1/5 成功（00:41 arxiv 200，随后 0/5）；GitHub/RSS/HN/Google 经代理同样 000。
  - `web_search`（duckduckgo）→ `provider_error`；`web_fetch` → `ECONNRESET`。
  - `dns-drift.log` 00:17：`ERROR: Could not fetch public IP`。
- **判读**：Windows 侧 `Test-NetConnection 151.101.67.42:443` / `1.1.1.1:443` 为 True，但 `Invoke-WebRequest` google/arxiv/github 均 TLS 超时；APNetwork 隧道适配器 Up。→ 隧道数据面故障，非 DNS、非 WSL 单独问题。
- **已尝试**：
  - `C:\Scripts\NetRepair.ps1 -OnlyIfBroken` → 180s 无输出（超时终止）
  - `C:\Scripts\APNetwork-reset.ps1` → 打印 Killing/Restarting，但 ap_network PID 仍 31964（00:29:13）
  - 直接 `Stop-Process -Id 31964 -Force` → **拒绝访问**（ap_network 为提权进程；WSL 侧 PowerShell 无权重启）
  - apnet_service64 监听 25017 / 28000；28000 试作 http/socks 代理失败
- **结论**：需人工在 Windows 侧（提权/托盘）重连或切换 APNetwork 节点。网络恢复后应补扫本窗口。

## 本机状态

- **gateway 11536**：12-15 14:05 重启（`gateway-restart.log` 06:05Z），uptime 10h25m，RSS ~3.3GB，CPU 60–67%。
- **leases**：`agent_database_leases` **8 行**（重启前 60）。
- **cron**：30 jobs / 18 enabled
  - `公网IP` error 1x、`Memory Dreaming Promotion` error 1x → `SQLite session reclamation commit checkpoint expired`（**重启后仍在**）
  - `memory-weekly-audit` / `Coder NightOps` error → 均为 13:52 gateway 重启造成 `job interrupted by gateway restart`（非真故障）
  - heartbeat-* 全部 skipped（`empty-heartbeat-file` / `cron-in-progress`）
  - `openclaw-news-digest` / Scout NightOps / Orchestrator NightOps ok
  - 存在 `npm i openclaw@2026.12.12` 更新 handoff 进程
- **NAS**：`/mnt/h` 可用 **76G（99%）**（12-15 13:52 为 0）；`WSL/` 最新归档仍 `openclaw-20261204-0300.tgz` → 断档 11 天；本机 native backup 12-15 14:10 verify OK（余 779G）。
- **news digest**：12-15 13:57 补产出 `news_digest_20261215_135717.html`（20,839 B）；今日 08:00 场待观察。
- 代理 25017 TCP ✅（上游隧道故障）；8080 FastAPI ✅ pid 730；MiniMax 直连不通（网络）。

## 本窗产出

- 无新增采集，未更新 graph / LanceDB（等网络恢复补扫）。
- 已写入 `agents/scout/memory/2026-12-16.md` 与 `HEARTBEAT.md`。

## P0 待处理

1. 🔴 **恢复外网隧道**（APNetwork 需 Windows 提权重连/换节点）。
2. 🔴 网络恢复后补扫 12-15 14:00 → 恢复时刻的 arXiv/GitHub/RSS/HN 增量。
3. 🔴 `openclaw doctor --state-sqlite compact`（reclamation checkpoint 错误重启未解）。
4. 🔴 NAS 备份断档 11 天，验证 12-16 03:00 场。
5. 🟡 10 天盲窗成因（Windows 电源 / WSL 唤醒）仍未排查。


---

## 🔁 补扫（20:10–20:36 CST，外网恢复后）

外网出口在 20:10 复核时已全部恢复（tavily / arxiv / github / serpapi 全部 200），据此对被阻断窗口做补扫：

- **采集窗口**：2026-12-15 14:00 → 2026-12-16 20:30 CST
- **输入**：`fetch_1216.sh`（arXiv 列表页 ×4 + API ×3 + HN + RSS）、`fetch_arxiv_range_1216.sh`（submittedDate 20261215–20261216，4 类）、`fetch_gh_1216.sh`（19 个 gh 文件：releases 42 / commits 28 / advisories 31）
- **arXiv**：range 462 篇（cs.AI 209 / cs.LG 159 / cs.CL 86 / cs.MA 8，均 <300 无截断）；union 955；**NEW 488 篇**
  - 发布日分布：12-15 371 / 12-14 136 / 12-13 23 / 12-12 15 / 12-11 31 …
  - `arxiv-1216-newids-final.json`（488 条）
- **News 源**：HN top30（items 19,640 B）、OpenAI RSS 895,953 B、The Decoder 20,069 B、Google AI Blog 30,698 B、Anthropic news 345,783 B
- **图谱快照**：`graphify-out/2026-12-16/` — nodes 644 / links 1253（arxiv 488 / releases 42 / commits 28 / advisories 31 / news 32）
- **合并主图**：`graph.json` → nodes 12962（+544）/ links 28346（+1181）；recluster 43 communities，`GRAPH_REPORT.md` 已刷新（26,169 B）
- **未做**：LanceDB（`nightly-scout` 表 764 行）仍停在 12-15 的 23 条策展；rows_1216 未做，留待下个定时场补

### 踩坑记录
- `build_graph_1216.py` 复制后 `sed s/1215/1216/` **改不到** `STAMP = '2026-12-15'`（含连字符）→ 图谱写到了 `2026-12-15/` 目录，覆盖了 12-15 快照 → 已改 STAMP/PREV 重建到 12-16（12-15 快照文件 mtime 变 20:34，内容已是 1216 版；12-15 原快照不可复得，仅有 merged 主图可追溯）
- `prep_arxiv_1216.py` 两次修正 hist 基线：① 只读 `*-parsed-*.json`（停在 1202），漏掉 1215 的 newids（4807）；② 补上 newids 后把自己刚写的 1216 文件也算进 hist → NEW=0。正确做法：hist 含所有 `*-newids-final.json` 但**排除当前 S**。
