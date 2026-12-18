# 夜间 Scout 报告 · 2026-12-18（执行于 00:30–00:45 CST）

采集窗口：2026-12-17 20:30 → 2026-12-18 00:40（趋势对比基准：12-17 00:40 上一场扫描）｜Scopes：AI / Agents / MCP

## 本窗增量

- **arXiv**：`submittedDate` 2026-12-17 与 2026-12-18 的 cs.AI 查询均 totalResults **0**；API 最新已入库条目停在 2026-12-16T18:59Z（12-16 批次 158 篇，12-15 批次 243 篇）。本窗无新增论文。
- **RSS**
  - OpenAI：906,730 B（+10,777 B vs 12-17 的 895,953 B）→ 1 条新条目
    - 12-17 00:00 PerfectTed is making AI everyone’s advantage
  - The Decoder：**+8 条**（12-17 白天）
    - 15:19 AI models uncover earliest known Shakespeare court document from 1593 in digitized legal records
    - 15:06 Physical Intelligence reveals new robotic model π1, hitting a nearly seven-minute task horizon
    - 12:47 GPT-6.3 Astra helps a Tsinghua researcher build a theoretical attack on widely used web and Bitcoin encryption
    - 12:03 OpenAI's "Dynamic Weird Machine Programming" lets AI adapt cyberattacks in real time
    - 11:56 Google releases Gemini Live 1 and Gemini Live Duplex 1 for voice and video conversations
    - 10:49 Google pays $1 billion and finally lets schools opt out of AI search after FTC privacy settlement
    - 10:27 Reports detail a $1.2 billion Taiwan pipeline funneling banned Nvidia Blackwell Ultra chips to China
    - 09:33 Meta launches Muse Video 2 and Muse Image 2 AI models
  - Google AI Blog：**恢复拉取**（此前 Tunnel 400）→ 2 条新条目
    - 12-17 14:00 What artists taught us about creative tools in 2026
    - 12-16 16:00 Advancing frontier cyber defense with Gemini Titanium
- **HN top30**：30 条，头部按分数 —
  - 3687 The end of Anna's Archive
  - 2278 Tell HN: Canada just passed privacy-destroying Bill C-22, companies are leaving
  - 517 Opus5.5 safeguards trigger when asking about Huawei GPU and local models
  - 483 Bill C-22's passage is a generational mistake
  - 268 Ask HN: Google disabled my company's billing mail out of the blue
  - 234 OpenCode ditches Electron for native Rust: up to 100x faster, 40 MB RAM
  - 121 CVE-2026-128988: PHP shell escaping bypass legacy charsets – command injection
  - 49 Mistral 5 Flash and Nano
- **图谱 / LanceDB**：增量中等但以新闻为主，本窗不重建图谱（主图最后构建 12-16 20:35）；`nightly-scout` 仍 **764 行**，最新 `date=2026-12-15`，**12-16、12-17 两天策展 rows 均缺**（`rows_1216.json` 不存在）。

## 本机与链路状态

- **Gateway**：pid 144377（12-16 21:49:17 启动），uptime 1d 2h46m，RSS 3.86GB（4,041,604 KB），CPU 130%。
- **外网直连**：tavily 302 / arxiv 200 / github 200 / serpapi 200 ✅；代理 25017 仍未监听（000），直连可用不阻塞。
- **MiniMax**：端点可达（无 key 探测返回 401 auth 错误，TLS 正常）。⚠️ 但今日 00:02、00:32 各有 1 次 `LlmIdleTimeoutError`（orchestrator main，MiniMax-M2.7，~59.8s）。
- **memory-lancedb-pro**：今日日志 34 行相关告警，仍见 auto-recall 15s 超时丢结果、extract-candidates qwen3:4b 超时。
- **SQLite / 内存**：reclamation 报错 0、heap critical 0、event loop degraded 0；1 次慢速 reclamation 警告（00:23 cold-maintain 2115ms resolved）。
- **news digest**：最近成功 12-17 08:03（`news_digest_20261217_080324.html`，20,522 B，message_id `om_x100b7d062217bca0b16ab04c57eda91`）；cron 状态 ok；下一场 08:00。
- **cron 总览**：18 个作业，14 ok / 3 error（均为已知既有项）/ 1 running（本作业重试）。
  - Life NightOps：error ×1，litellm profile auth（已知）
  - 公网IP：error ×4，Token Plan 2056 用量上限（已知）
  - memory-weekly-audit：error ×2，gateway 重启打断（已知）
- **NAS `/mnt/h`**：可用 **65G / 100%** ⚠️（略高于 64G guard 阈值，旧归档清理仍待 ZP 授权）。
- **备份**：12-17 03:49 native-backup verify OK；12-18 03:00 场待跑。
- **DNS**：5.34.217.58 无变化。
- **OpenRouter 余额**：仍未知（本地无 openrouter auth profile，需 ZP 提供查询路径）。

## 🔴 本窗告警

1. **Scout NightOps 00:30 首次执行失败**：`cron: isolated agent setup timed out before runner start`（与 12-16 升级后同一症状，单次）；00:31:30 自动重试后本场成功运行。
2. **orchestrator main 夜间 2 次 MiniMax IdleTimeout**（00:02、00:32，M2.7，~60s）；12-17 全天曾记录 182 次 LlmIdleTimeout、422 candidate_failed、200 compaction failed，需继续观察是否回潮。
3. **LanceDB `nightly-scout` 策展缺口扩大为 2 天**（12-16、12-17 均缺，表仍 764 行）。
4. **NAS 65G / 100%** 持续紧张。

## P0 待处理

1. 补 12-16、12-17 的 LanceDB 策展 rows（生成 `rows_1216.json` / `rows_1217.json` → 写入 `nightly-scout`）。
2. NAS 清理（65G / 100%，待 ZP 授权）。
3. OpenRouter 余额仍未知（需可查询路径）。
4. memory-lancedb-pro 抽取/召回超时配置（需 Owner 批）；orchestrator main 上下文压力与 MiniMax 超时观察。

## ⚠️ 更正（2026-12-18 00:40 心跳复核）— 本文「arXiv 本窗无新增论文」是**假零信号**，实为 612 篇漏采

**结论**：本文「arXiv：submittedDate 20261217 / 20261218 查询均 totalResults 0 → 本窗无新增论文」**不成立**。经第二条路径交叉校验，2026-12-17 公告批次实际有 **612 篇**（cs.AI 227 / cs.LG 258 / cs.CL 111 / cs.MA 16，去重后 468 个唯一 id），全部**不在采集器 seen-pool** 中。

**根因（与 11-28 那次不同，是新的 off-by-one）**：
1. **提交日 ≠ 公告日**：arXiv API 的 `submittedDate` 过滤按**提交时刻**归档，而列表页按**公告日**归档。2026-12-17 公告的论文，其 `published` 多数是 **2026-12-16**（UTC 18:59 前后 = ET 14:00 截稿线），只有少数落在 12-17。因此 `submittedDate:[202612170000 TO 202612182359]` 恒为 0 —— **查询日期应取「公告日 − 1」**。
2. **采集器本窗根本没跑 fetch**：`fetch_*.sh` 最新只到 `fetch_1216.sh`（12-16 20:15），`scout-raw/` 无任何 `1217`/`1218` 原始文件 → 本窗走的是 API-only 路径，list 路线（权威路径）缺失。
3. 12-16 公告批次同样漏采 **117 篇**（去重前 525）。

**已执行修复**：
- 新建 `fetch_arxiv_backfill_1217.sh`：以 list 页公告日 id 为准，`id_list` 按 **每批 ≤50** 反查（>713 会触发 `Request Line is too long`）。
- 回补 **585 篇**元数据 → `scout-raw/arxiv-backfill-1216-1217-parsed.json`（已并入 `arxiv-backfill-parsed-1217.json` 以进入采集器 pool glob）。
- 校验：Dec-17 公告批次 **612 篇 → 仍漏 0 篇**；collector pool 6427 → 7012。

**明细分层**（Dec-17 公告批次 cs.AI 227 篇）：
- `published` = 2026-12-16 的 **158 篇**（真正当日新投）
- `published` 更早的 **69 篇**（cross-list / replacement / 换分类）
→ 即便只按「当日新投」口径，12-17 窗口也应有 **158 篇**而非 0。

**教训**：11-28 的交叉校验原则再次生效，但**这次不是 max_results 截断，而是「提交日 vs 公告日」语义错位 + fetch 脚本未按窗口生成**。任何 arXiv「零新增」都必须用 list 页公告日交叉校验；且每场采集前先确认 `fetch_<窗口>.sh` 与 `scout-raw/*-<窗口>.*` 存在。

**未完成（需下个窗口接手）**：本回补只补齐**元数据**；`rows_1216.json` / `rows_1217.json` 策展行仍缺 → LanceDB `nightly-scout` 表仍停在 764 行。
