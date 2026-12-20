# 夜间 Scout 报告 · 2026-12-21（执行于 00:30–00:45 CST）

采集窗口：2026-12-20 00:40 → 2026-12-21 00:40（对比基准：12-20 00:40 上一场扫描）｜Scopes：AI / Agents / MCP

## 本窗增量

- **arXiv**：1221 窗口已于 00:08 预采集，00:33 复跑 `collect_arxiv_window.sh 1221` → **COLLECT_OK**；`verify_arxiv_coverage.py 1221` **PASS**（pool 13555，所有可见公告日 missing=0）。
  - **NEW 0 篇**。4 个公告 list 页与 1220 快照 `cmp` **逐字节一致**（`SAME`）；页面最新 `<h3>` 批次仍为 **Fri, 18 Dec 2026**。
  - 口径确认：arXiv 周六/日不公告；周一 21 Dec 批次预计 **12-21 09:00 CST** 上线，将由 **12-22 00:08 预采集（窗口 1222）** 捕获。本窗为**真实零**，非漏采。
- **RSS**
  - OpenAI：**+0 条**（1481 → 1481）
  - The Decoder：**+10 条**（feed 仅保留 10 条，已整批滚动替换）
    - 12-21 00:03 Nervous lenders are reportedly closing the door on five-year loans for OpenAI
    - 12-20 23:54 Tech companies are using terms of service to block independent AI tests
    - 12-20 21:58 OpenAI shows the AI self-optimization potential Anthropic warned about
    - 12-20 21:38 Meta turns your Muse AI chats into personalized Instagram and Facebook ads
    - 12-20 21:15 Maybe your AI setup doesn't need a whole team of agents after all
    - 12-20 19:56 Neil Lawrence says AI can now handle "almost any abstract deductive thinking" humans have done
    - 12-20 19:15 OpenAI claims its internal AI model has cracked another major unsolved problem in mathematics
    - 12-20 18:35 China's "World AI Cooperation Organization" officially begins operations in Shanghai
    - 12-20 18:00 Simple AI agents outperform complex analysis tools at detecting software logic bugs
    - 12-20 02:46 OpenAI's AI agents took on more research decisions while humans lost track
  - Google AI Blog：**+0 条**（20 → 20）
  - Anthropic news：**+0 条**（首页 29 个 slug 与 1220 一致）
- **HN top30**：30 条；仅 **2/30** 与昨日榜单重合（28 条新上榜），头部按分数 —
  - 2731 Anthropic is becoming one of the greatest threats to scientific freedom
  - 1691 Tell HN: Opus 5.5 refuses to work on any “biology-adjacent” code
  - 912 Don't pay Claude API rates
  - 841 Block Anthropic traffic from your websites
  - 463 What code looks like when you're blind
  - 436 1Password to stop using Linux devices after fake job interview led to breach
  - 405 Woman experienced 'hibernation-like' state in winter for more than 30 years
  - 378 TypeScript's new Content Mapper API is a big deal
  - 371 Cloudflare blocks users who try to avoid being fingerprinted
  - 342 City Wikis could make the internet kinda fun again
  - 336 The rank conjecture of Birch and Swinnerton-Dyer for elliptic curves over Q
  - 232 Show HN: A web browser for going down rabbit holes
  - （其余 18 条见 `scout-raw/hn-items-1221.json`）
- **图谱 / LanceDB**：本窗不重建图谱（主图仍为 12-16 20:35 构建，12,962 nodes）；LanceDB `nightly-scout` **944 行**，日期覆盖 12-15（23）/ 12-16（45）/ 12-17（45）/ 12-18（45）/ 12-19（45），max date=**2026-12-19**。12-20、12-21 两窗均为 0 新增，无需策展，可执行缺口 0。

## 本机与链路状态

- **Gateway**：pid 144377（12-16 21:49:17 启动），uptime **4d 02h47m**，RSS **3.47GB**（3,622,012 KB），CPU **137%**。
- **SQLite / 内存**：reclamation 报错 0、heap critical 0、event loop degraded 0；⚠️ 今日新增 `slow SQLite transaction hold` **10 次**、`slow SQLite reclamation Worker operation` **4 次**；`main-thread stall` 2 次（00:03:21 301ms、**00:31:45 6,468ms**，另 6012ms 同刻）。
- **MiniMax**：端点可达（无 key 探测 404）；今日 orchestrator main **2 次** `LlmIdleTimeoutError`（00:02:25、00:32:20，MiniMax-M2.7，~59.9s）；12-20 全天 **44 次**（12-19 为 38 次，继续上升）。
- **memory-lancedb-pro**：今日前 35 分钟已 **9 次** `before_prompt_build` 15s hook 超时、5 次 auto-recall 超时、3 次 qwen3:4b extract-candidates 超时；12-20 全天 hook 超时 **195 次**、extract-candidates 超时 167、merge 超时 78、late auto-recall 丢弃 101。
- **外网出口**：直连 tavily 302 / arxiv 200 / github 200 ✅；代理 `172.18.160.1:25017` 监听正常；但 blog.google、Anthropic、HN API 经代理超时（60s）→ 本场 unset 代理直连全部 200 成功。
- **news digest**：12-20 08:03（20,759 B，`om_x100b7d45f8c4c8a8b16ee1e355213d2`）与 08:06（21,269 B，`om_x100b7d45f05b28a4b1f98d947cf11c1`）双份产物仍在（crontab 与 openclaw cron 双入口问题待 ZP 决定）；下一场今日 08:00。
- **cron 总览**：18 个作业，**15 ok / 1 error / 2 running**（running 为 heartbeat-orchestrator 与本场 Scout 重试）
  - Scout NightOps：error（本场 00:30 首跑 setup timeout，正在重试运行）
  - memory-weekly-audit：error（consecutiveErrors=2，diagnostic 仍为 `SQLite session reclamation commit checkpoint expired`；下次 08:00）
  - 12-20 日志 setup timeout 事件：Memory Dreaming Promotion ×2、Scout NightOps ×2、openclaw-news-digest ×2、公网IP ×1
- **NAS `/mnt/h`**：可用 **47G / 100%** ⚠️（较昨日 53G 再降）；12 份 tgz，回收站守卫正常；12-21 03:00 备份待跑；C: 17G / 97%。
- **DNS**：5.34.217.58 无变化（00:17 检查）。
- **OpenRouter 余额**：仍未知（本地无 auth profile）。

## 🔴 本窗告警

1. **Scout NightOps 00:30 首跑再次失败**：`cron: isolated agent setup timed out before runner start`，**连续第 4 天**（00:31:00，lastDurationMs 60,215）；00:31:30 自动重试后本场成功运行。
2. **新证据指向 gateway 主线程卡顿**：00:31:45 出现 **6.47s main-thread stall**，今日另有 10 次 slow SQLite transaction hold、4 次 slow reclamation worker operation —— 时间与 setup timeout 高度重合，疑为连续 setup 超时根因，建议优先排查。
3. **orchestrator main MiniMax IdleTimeout 持续上升**：今日 2 次；12-20 全天 44 次（12-19 38 次）。
4. **memory-lancedb-pro 超时仍密集**：12-20 全天 195 次 15s hook 超时；今日前 35 分钟已 9 次，影响 auto-recall 与记忆抽取。
5. **memory-weekly-audit 连续 2 次 error**，work 库 SQLite 会话回收问题未解，下次 08:00。
6. **NAS 47G / 100%**，空间跑道告警升级。

## P0 待处理

1. 排查 gateway main-thread stall（6.47s）与 slow SQLite transaction hold → 定位 Scout NightOps 连续 4 天 setup timeout 根因。
2. NAS 清理（47G / 100%，待 ZP 授权）。
3. `openclaw doctor --session-sqlite recover --session-sqlite-agent work` 修复 memory-weekly-audit。
4. 排查 orchestrator main MiniMax 60s idle timeout（12-20 44 次）。
5. memory-lancedb-pro qwen3:4b 超时 / 上下文上限配置（需 Owner 批）。
6. 日报双推入口（crontab vs openclaw cron）由 ZP 决定保留哪条；OpenRouter 余额查询路径仍未知。
