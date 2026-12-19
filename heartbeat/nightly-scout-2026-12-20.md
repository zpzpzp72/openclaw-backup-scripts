# 夜间 Scout 报告 · 2026-12-20（执行于 00:30–00:45 CST）

采集窗口：2026-12-19 00:40 → 2026-12-20 00:40（对比基准：12-19 00:40 上一场扫描）｜Scopes：AI / Agents / MCP

## 本窗增量

- **arXiv**：1220 窗口已于 00:10 预采集完成，00:32 复跑 `collect_arxiv_window.sh 1220` → **COLLECT_OK**；`verify_arxiv_coverage.py 1220` **PASS**（pool 13555，所有可见公告日 missing=0）。
  - **NEW 0 篇**（真实零：周六/周日 arXiv 无新公告批次；4 个 list 页与 1219 快照逐字节一致 `cmp SAME`，union 0 / hist 13265）
  - 口径说明：本窗为**周末真实零**，非 12-18 那种「假零」；采集链正常区分。
- **RSS**
  - OpenAI：**+6 条**（feed 1475 → 1481；pubDate 均为 12-18，抓取后新出现）
    - 19:30 CST Staying in the loop: Measuring human oversight of agent-mediated AI research
    - 16:00 CST How we built Intelligent UI in ChatGPT
    - 08:00 CST How a small wealth firm puts ChatGPT, Codex, and dots to work
    - 08:00 CST Qodo reviews code 1.5x as fast with 50% fewer tokens
    - 08:00 CST Market beyond your means
    - 08:00 CST From better models to faster inference with Etched
  - The Decoder：**+10 条**（feed 仅保留 10 条已滚满）
    - 22:30 OpenAI launches Skydive to let ChatGPT control computers via live video
    - 22:17 Anthropic built Rattle, a Rust-inspired language that formally verifies code down to machine level
    - 20:48 Multi-agent AI systems fall prey to bureaucracy and herd mentality, study shows
    - 20:41 US police use AI to match bullet casings in minutes, but federal experts warn it could fragment national crime databases
    - 20:31 Former researchers accuse OpenAI and Anthropic of bending safety standards to keep up in the AI race
    - 20:04 Anthropic to block Claude users from AI pretraining research while exempting its own labs
    - 19:09 Google Deepmind safety researcher steps down, warns we could lose control of AI
    - 18:00 Meta's Muse Glimmer 1.5 runs locally on a single graphics card with 24GB of memory
    - 16:50 GPT-6.3 Astra turns $500 into a quindecillion dollars by exploiting a loophole in a business simulation
    - 03:14 Microsoft moves up its quantum-safe encryption deadline to the end of 2027, citing AI risks
  - Google AI Blog：**+1 条**（pubDate 12-19 00:00 CST）Google's 2026 year in review: Research breakthroughs for the agentic era
  - Anthropic news：**+1 条**（12-18）Expanding our safeguards on AI research
- **HN top30**：30 条；29/30 与昨日榜单不同（榜单完全换血），头部按分数 —
  - 1363 Anna's Archive Torrent Swarm Triage
  - 775 Gemini Helium
  - 752 Anthropic's Rattle Language
  - 712 Wix refunded my com domain transfer, locked my account, and now claims ownership
  - 676 Muse Glimmer 1.5
  - 619 GTA VI Now Playable at 30 FPS on Linux
  - 489 Anthropic is becoming one of the greatest threats to scientific freedom
  - 419 New versions of CockroachDB are going to be closed source
  - 379 Show HN: 107.9 tok/s on one RTX 3090 with Mistral 5 Nano (95B)
  - 367 Bongo Cat
  - 360 Cyberpunk 2077 playable at 70fps on Linux on M5 Max MacBook
  - 356 Ask HN: How can one help improve open models?
  - 331 Redis confirms GitHub breach: Hijacked accounts hit signing key
  - 253 The Wastefulness of Tech
  - 230 Gitlab.com now supports post-quantum SSH keys
  - （其余 15 条见 `scout-raw/hn-items-1220.json`）
- **图谱 / LanceDB**：本窗不重建图谱（主图仍为 12-16 20:35 构建，12,962 nodes）；LanceDB `nightly-scout` **944 行**，日期覆盖 12-15（23）/ 12-16（45）/ 12-17（45）/ 12-18（45）/ 12-19（45），max date=**2026-12-19**，策展缺口 0 天（12-20 周末零无需策展）。

## 本机与链路状态

- **Gateway**：pid 144377（12-16 21:49:17 启动），uptime 3d 02h43m，RSS 3.85GB（4,040,936 KB），CPU 132%；watchdog 提示 CPU 持续满载（130%+）。
- **SQLite / 内存**：reclamation 报错 0、heap critical 0、event loop degraded 0；degradation-rate 0/h；C: 33G / NAS: 53G。
- **MiniMax**：端点可达（无 key 401）；⚠️ 今日 00:02:17、00:32:16 各 1 次 `LlmIdleTimeoutError`（orchestrator main，MiniMax-M2.7，~60s）；12-19 全天 **38 次**（12-18 为 35 次，仍处高位）。
- **memory-lancedb-pro**：今日日志 42 行相关告警，7 次 `before_prompt_build` 15s hook 超时；另有 qwen3:4b extract-candidates / merge 超时 10 次、1 次 400 上下文超限（4464 tokens > 可用 context）。12-19 全天：hook 15s 超时 **189 次**（~8/h 稳态）、qwen3:4b 超时 236 次、ctx 400 2 次。
- **外网出口**：直连 tavily 302 / arxiv 200 / github 200 / serpapi 200 ✅；代理 `172.18.160.1:25017` 监听正常（arxiv 200 0.39s、github 200 11.6s），但对 blog.google、HN API 出现 SSL/tunnel 失败 → 本场改用直连抓取成功。
- **news digest**：12-19 08:03 成功（`news_digest_20261219_080326.html`，20,472 B，message_id `om_x100b7d68d20d48acb4cd8e0a685ace5`）；下一场今日 08:00。
- **cron 总览**：18 个作业，**16 ok / 2 error**
  - Scout NightOps：error（本场 00:30 首跑 setup timeout，00:31:30 自动重试后本场成功运行）
  - memory-weekly-audit：error（consecutiveErrors=2，diagnostic 为 `SQLite session reclamation commit checkpoint expired` / 上次被 gateway 重启打断，已知）
  - 12-19 日志另有 setup timeout：Memory Dreaming Promotion ×2、heartbeat-main ×1、公网IP ×1（每条多日志行）。
- **NAS `/mnt/h`**：可用 **53G / 100%** ⚠️；主目录 11 份 tgz，回收站无 tgz；12-20 03:00 备份待跑；MAX_BACKUPS=15 仍未触发。
- **DNS**：5.34.217.58 无变化；memory 每日备份 12-19 21:49 成功（9.83MB）。
- **OpenRouter 余额**：仍未知（本地无 auth profile）。

## 🔴 本窗告警

1. **Scout NightOps 00:30 首跑再次失败**：`cron: isolated agent setup timed out before runner start`（连续**第 3 天**，lastDurationMs 60,216）；00:31:30 自动重试后本场成功运行。需排查连续 setup 超时是否与 gateway 高 CPU / 启动负载相关。
2. **orchestrator main MiniMax IdleTimeout 2 次**（00:02、00:32，M2.7，~60s）；12-19 全天 38 次（较 12-18 的 35 次略升）。
3. **memory-lancedb-pro 插件超时持续**：今日 7 次 15s hook 超时；12-19 全天 189 次 hook + 236 次 qwen3:4b 超时 + 2 次 400 ctx 超限，影响 auto-recall / 记忆抽取。
4. **memory-weekly-audit 连续 2 次 error**，diagnostic 指向 work 库 `SQLite session reclamation commit checkpoint expired`。
5. **NAS 53G / 100%** 持续紧张，空间跑道告警未解。
6. **Gateway CPU 132%** 持续满载（watchdog 多次 WARN），虽 event loop degraded 日志为 0，需关注。

## P0 待处理

1. 排查 Scout NightOps 连续 3 天 00:30 首跑 setup timeout。
2. NAS 清理（53G / 100%，待 ZP 授权）。
3. memory-weekly-audit 的 work 库 SQLite 会话回收问题（`openclaw doctor --session-sqlite recover --session-sqlite-agent work`）。
4. 排查 orchestrator main 的 MiniMax 60s idle timeout（12-19 38 次）。
5. memory-lancedb-pro qwen3:4b 超时 / 上下文上限配置（需 Owner 批）。
6. OpenRouter 余额查询路径仍未知。
