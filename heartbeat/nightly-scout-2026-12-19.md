# 夜间 Scout 报告 · 2026-12-19（执行于 00:30–00:45 CST）

采集窗口：2026-12-18 00:40 → 2026-12-19 00:40（对比基准：12-18 00:40 上一场扫描）｜Scopes：AI / Agents / MCP

## 本窗增量

- **arXiv**：1219 窗口已于 00:08 提前采完，`collect_arxiv_window.sh 1219` → COLLECT_OK；`verify_arxiv_coverage.py 1219` **PASS**（所有可见公告日 missing=0，pool 13555）。
  - **NEW 593 篇**（cs.AI 327 / cs.LG 296 / cs.CL 143 / cs.MA 18；含跨类重复分类）
  - published 分布：12-17 **436** / 12-16 75 / 更早 82；按「公告日=published+1」口径，本批正落 12-18 公告，未被误算
  - 采后守卫再次生效：4 个 list 页均以 `</html>` 收尾、API 以 `</feed>` 收尾（结构完整性判 stale）
- **RSS**
  - OpenAI：908,239 B（+1,509 B vs 上一场 906,730）→ **1 条新条目**
    - 12-18 16:00 CST Introducing GPT-Live-1.2 with full-duplex video
  - The Decoder：**+10 条**（12-18 凌晨至晚，feed 仅保留 10 条已滚满）
    - 23:10 UK Parliament isn't letting Anthropic off the hook over that redacted METR report
    - 21:22 Personal AI agents stumble on social cues and honesty in Scale Labs' new PSI Bench tests
    - 19:49 Mistral 5 Flash scores 40 on the Intelligence Index, making it the top open model built outside China
    - 19:05 Meta's new voice model keeps talking while a text model does the heavy lifting
    - 18:39 Perplexity wades into the AI coding wars with model-agnostic agents
    - 18:03 Nous Research launches Hermes Mobile for iPhone and Android...
    - 16:55 Google will ban AI agents from accessing its ad platforms starting in January 2027
    - 04:02 Claude's new Quick Write feature lets you dictate into almost any desktop app
    - 03:25 Suspected AI-powered cyberattacks continue to hit the private sector and US government
    - 02:39 Anthropic publishes hundreds of AI-generated biology hypotheses
  - Google AI Blog：**+2 条**（12-18 01:00 CST）
    - Introducing EmbeddingGemma for Biomedicine
    - Try the new Google Finance app on iOS for real-time market data and instant insights.
  - Anthropic news：**+1 条**（12-17）Introducing Claude Conjectures（开放科学假设目录 + 最高 $100M grants）
- **HN top30**：30 条，头部按分数 —
  - 1912 Own Your Phone
  - 1592 Bill C-22's passage is a generational mistake
  - 1560 Mistral 5 Nano and Flash
  - 995 Goodbye Electron: Native desktop and web on Rune
  - 852 Unshredding the Epstein Files
  - 670 The Hacker News community in your city
  - 544 1Password autofill leaked name, email and partial card numbers
  - 500 Long Live Anna's Archive
  - 483 NoModem – LTE on a $5 ESP32-S3
  - 461 Magnolia, a free post-quantum CA operated in Europe
  - 310 Lies, Damned Lies, and AI Benchmarks
  - 79 GPT‑Live‑1.2 with full-duplex video
- **图谱 / LanceDB**：本窗不重建图谱（主图仍为 12-16 20:35 构建，12,962 nodes）；LanceDB `nightly-scout` 昨日已补 **+90 行**（12-16、12-17 各 45）→ **854 行**，最新 date=2026-12-17；**12-18、12-19 策展 rows 仍缺**（`rows_1218.json` / `rows_1219.json` 均不存在，缺口重新为 2 天）。

## 本机与链路状态

- **Gateway**：pid 144377（12-16 21:49:17 启动），uptime 2d 2h46m，RSS 4.29GB（4,286,460 KB），CPU 126%。
- **SQLite / 内存**：reclamation 报错 0、heap critical 0、event loop degraded 0。
- **MiniMax**：端点可达（无 key 401）；⚠️ 今日 00:02:17、00:32:16 各 1 次 `LlmIdleTimeoutError`（orchestrator main，MiniMax-M2.7，~59.9s）；12-18 全天 35 次（较 12-17 的 182 次明显回落，但仍未归零）。
- **memory-lancedb-pro**：今日日志 42 行相关告警，其中 8 次 `before_prompt_build` 15s 超时，另有 qwen3:4b extract-candidates / merge / dedup 超时。
- **外网直连**：tavily 200 / arxiv 200 / github 200 / serpapi 200 ✅；**代理 25017 已恢复监听**（此前为 closed）。
- **news digest**：12-18 08:03 成功（`news_digest_20261218_080337.html`，21,574 B，message_id `om_x100b7d73cb3ec0b0b105bdaaf18e38a`）；下一场今日 08:00。
- **cron 总览**：18 个作业，**15 ok / 3 error**
  - Scout NightOps：error（本场 00:30 首跑 setup timeout，正在重试）
  - 公网IP：error（Token Plan 用量上限，已知）
  - memory-weekly-audit：error（gateway 重启打断，已知）
  - 12-18 日志另有 heartbeat-orchestrator **3 次 setup timeout + 2 次 job execution timeout（model-call-started）**，公网IP 1 次 setup timeout。
- **NAS `/mnt/h`**：可用 **59G / 100%** ⚠️；主目录 10 份 tgz（58.4GB），回收站无 tgz；12-19 03:00 备份待跑。
- **DNS**：5.34.217.58 无变化；memory 每日备份 12-18 21:49 成功（9.83MB）。
- **OpenRouter 余额**：仍未知（本地无 auth profile）。

## 🔴 本窗告警

1. **Scout NightOps 00:30 首跑再次失败**：`cron: isolated agent setup timed out before runner start`（连续第 2 天，单次）；00:31:30 自动重试后本场成功运行。
2. **orchestrator main MiniMax IdleTimeout 2 次**（00:02、00:32，M2.7，~60s）；12-18 全天 35 次，未回潮到 182 次但持续存在。
3. **heartbeat-orchestrator 12-18 出现 3 次 setup timeout + 2 次执行超时（model-call-started）**，需要单独关注是否与 MiniMax 延迟相关。
4. **memory-lancedb-pro 插件超时仍密集**（今日 00:22–00:32 已 8 次 15s hook 超时），影响 auto-recall / 记忆抽取。
5. **NAS 59G / 100%** 持续紧张，空间跑道告警未解。
6. **LanceDB 策展缺口回到 2 天**（12-18、12-19）。

## P0 待处理

1. 补 12-18、12-19 的 LanceDB 策展 rows（`rows_1218.json` / `rows_1219.json` → 写入 `nightly-scout`）。
2. NAS 清理（59G / 100%，待 ZP 授权）。
3. 排查 heartbeat-orchestrator 的 setup/执行超时与 orchestrator main 的 MiniMax 60s idle timeout。
4. memory-lancedb-pro qwen3:4b 超时配置（需 Owner 批）。
5. OpenRouter 余额仍未知（需可查询路径）。
