# 夜间 Scout 报告 · 2026-12-17（执行于 00:30–00:40 CST）

采集窗口：2026-12-16 20:30 → 2026-12-17 00:40｜Scopes：AI / Agents / MCP

## 本窗增量（小）

- **arXiv**：`submittedDate:[202612170000 TO 202612172359]` cs.AI → totalResults **0**（12-17 提交批次尚未到 20:00 公告场），无新增论文。
- **RSS**
  - OpenAI：895,953 B，与 12-16 20:10 抓取字节数一致 → 无新条目。
  - The Decoder：+3 条（近 4h）
    - 00:19 OpenAI warns AI could erode human agency and calls for slower progress
    - 23:03 Blacklight Science uses AI to flag 500 research papers with random-number-generation issues
    - 22:03 OpenAI's Skydive allegedly cheated at Minecraft the moment its human walked away
  - Google AI Blog：拉取失败（Tunnel connection failed: 400）。
- **HN top30**：抓到 20 条，头部 —
  - 2417 Researcher releases iOS zero-day after no response from Apple
  - 1036 OpenPilot 1.0
  - 919 Rtings discovers TV firmware mentioning their name, used to cheat during testing
  - 548 Gemini Decision 2
  - 395 AI attack tools are making margin calls on tech debt
- **图谱 / LanceDB**：增量过小，本窗不重建图谱；`nightly-scout` 表仍 764 行，**12-16 策展 rows 仍缺**（`rows_1216.json` 不存在）。

## 本机与链路状态

- **Gateway**：pid 144377（21:49:17 启动），uptime 2h45m，RSS 2.91GB，CPU 238%（峰值 980% 已回落，仍 >200%）。
- **外网直连**：tavily 200 / arxiv 200 / github 200 / serpapi 200 ✅；**代理 25017 未监听**（返回 000），直连正常故不阻塞。
- **MiniMax API**：200 ✅。
- **news digest**：最近成功 12-16 08:03（20,039 B）；下一场 08:00。
- **NAS `/mnt/h`**：可用 **70G / 100%** ⚠️（旧归档清理待 ZP 授权）。
- **SQLite**：reclamation 报错 0、heap critical 0；`slow SQLite transaction hold` 24 次。
- **delivery_queue**：316 failed 均为历史 `completed_permanent` 记录，无 pending。

## 🔴 本窗告警

1. **orchestrator main 会话 00:30–00:32 连续失败**：MiniMax 429 → GLM-5.3-Flash 402 → auto-compaction failed（387 消息 / ~246KB）→ `livenessState=blocked`；随后 fallback `candidate_succeeded`。
   底层仍在的坑：`memory-lancedb-pro` 抽取模型 ollama qwen3:4b `n_ctx=4096` < 抽取 prompt 4292 token（400），叠加 auto-recall 15s 超时。
2. **heartbeat-scout 23:27 失败**：`cron: job execution timed out (last phase: model-call-started)`。
3. **LanceDB `nightly-scout` 12-16 策展缺口未补**（764 行，最新 date=2026-12-15）。

## P0 待处理

1. 补 12-16 的 LanceDB 策展 rows（需生成 `rows_1216.json` → 写入 `nightly-scout`）。
2. NAS 清理（70G / 100%，待 ZP 授权）。
3. OpenRouter 余额仍未知（需可查询路径）。
4. orchestrator 主会话 compaction blocked + litellm 402 / MiniMax 429 回退链，建议清上下文或修 lancedb 抽取配置（需 Owner 批）。
