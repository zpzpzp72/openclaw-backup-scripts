# Life Agent 日报 · 2026-12-21

> 指令源：agents/life/DIRECTIVE.md；巡检清单：scratch HEARTBEAT.md（revision 5）。
> 本场为当日首场，当天报告此前不存在，本文件为新建主报告，后续各场只追加增量。

## 增量 · 00:22 心跳场

### Step 1 当天产物
- B站日报 / 新闻摘要：尚未到点（08:00 / 10:00），正常时序，非 🔴。
- 上游 Scout：`heartbeat/nightly-scout-2026-12-21.md` 尚未生成（Scout NightOps 00:30 之后）；最近可用为 `heartbeat/nightly-scout-2026-12-20.md`。

### Step 2 增量复盘
- 12-20 日报 top10 对日报 top10：总播放 1,141.8→1,191.3 万（+4.3%）；加权点赞 6.230%→4.667%（−1.56pp）；加权币藏 1.648%→2.130%（+0.48pp）；加权弹幕 0.131%→0.867%（+0.74pp）；最高单条 226.6→445.6 万；两天 top10 零重合。
- 明确 AI 内容 3 条 / 196.0 万 / 16.4%（12-19 为 5 条 / 565.0 万 / 49.5%）。占比回落但仍处高位。
- 本场无新数据，指标不重算。

### Step 3 选题建议
- 12-20 已有 12 条选题（00:52 / 08:22 / 10:22 场各 4 条），本场不重复产出；待 12-21 首份日报与摘要出齐后再补新角度。

### Step 4 落盘
- 已建 `heartbeat/nightly-life-2026-12-21.md`、`memory/nightly-life-2026-12-21.md`、`agents/life/memory/2026-12-21.md`。

### Step 5 异常清单
- 🟡 MiniMax Token Plan 限流已持续第 4 天：12-20 全天 116 条 429，12-21 00:00 起 0 条（连续第 38 窗清零），仍不判为恢复。建议：充值或降额，本场不自行重试。
- 🟡 `LlmIdleTimeoutError` 1 次（~00:02，M2.7，59.9s，02 分档），每小时 02/32 分漂移形态延续，第 4 天。
- 🟢 `context_overflow` 0。
- 🟡 Gateway 单核 CPU 137%、RSS 3.54 GB、uptime 4d02h33m；持续高位仍未定性。
- 🟡 沿用未决：新闻摘要双执行源重复推送（约 3 周）、OpenRouter 402 致 B站日报无 AI 点评、B站日报邮件未启用（`BILIBILI_RECIPIENTS`）、LiteLLM 坏 profile 与 `ollama/qwen3:4b-instruct` 上下文、gateway setup timeout 跨 job、NAS `/mnt/h` 可用 53 G、缺 owner 通道。均只写建议，不动手。
