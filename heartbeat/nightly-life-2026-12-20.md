# Life 日报 · 2026-12-20

> 本文件由 heartbeat-life cron 逐场追加，每场只写增量。00:59 Life NightOps 若成功产出正式日报，则以本文件为增量补充。

## 增量 · 00:22 心跳场（当日首场）

### Step 1 当天产物核查
- `reports/news_digest_20261220_*.html`：尚无（当日双源摘要预定 08:03 / 08:05 产出，未到点，**非故障**）。
- `reports/bilibili-hot-daily/bilibili_hot_2026-12-20.md`：尚无（预定 10:00 产出，未到点，**非故障**）。
- 12-19 两条第一方管线产物齐备：摘要两份 `news_digest_20261219_080326.html`（20,472 B）/ `news_digest_20261219_080504.html`（19,973 B）；B站日报 `bilibili_hot_2026-12-19.md`（8,136 B）。
- 上游 Scout：`heartbeat/nightly-scout-2026-12-20.md` 尚未生成（12-19 那份 00:37 生成，当日上游预计 00:37 前后出），当前可用最近一份为 `heartbeat/nightly-scout-2026-12-19.md`（6,049 B）。

### Step 2 增量复盘
- 12-19 全天无新数据管线增量（摘要 08:03、B站日报 10:00 各一次）；本场无可对比的新数据 → 本场不做指标比较。
- 12-19 日报 top10 关键读数沿用当日 10:22 场结论（总播放 1,141.8 万、加权点赞 6.230%、加权币藏 1.648%、AI 内容占 top10 播放 49.5%），本场不重复。

### Step 3 选题建议
本日首场暂无新素材，暂不给新选题，待 08:03 摘要与 10:00 B站日报到点后再基于当日实际数据出题。

### Step 5 异常清单
- 🟢 MiniMax 429：12-20 00:00 起 0 条（跨日清零）；12-19 全天累计 **115 条**，本日第 5 次复发在 23:26:17（runId 39d913e6）。账号级限流已持续 3 天。**建议（需 owner）**：充值或降额，保留 deepseek-flash 兜底。
- 🟡 `LlmIdleTimeoutError`：本窗 1 次（M2.7，59.9s，orchestrator main），与每小时 02/32 分固定超时同源。
- 🟢 `context_overflow` 本窗 0。
- 🟡 `memory/2026-04-15.md` 于 12-19 23:21 被重写（548,879 B），属 main agent 记忆流程，非 Life 管线，来源未确认，未介入。
- Gateway pid 144377，uptime 3d02h33m，RSS 3.92 GB，CPU 132%。

## 增量 · 00:52 心跳场

### Step 1 当天产物
- 上游 Scout 到位：`heartbeat/nightly-scout-2026-12-20.md`（7,290 B，00:37）。arXiv 1220 窗口 PASS，**NEW 0 篇**（周六/周日真实零，4 个 list 页与 1219 快照 `cmp SAME`，与 12-18 那种「假零」性质不同）。RSS：OpenAI +6（Staying in the loop / Intelligent UI in ChatGPT / Qodoo 50% fewer tokens / Etched 等）、The Decoder +10（OpenAI Skydive 让 ChatGPT 通过实时视频控电脑 / Anthropic Rattle 形式化验证语言 / Meta Muse Glimmer 1.5 单卡 24GB 本地跑 / GPT-6.3 Astra 业务模拟漏洞）、Google AI Blog +1（2026 year in review: agentic era）、Anthropic +1（Expanding our safeguards on AI research）。HN top30 **29/30 换血**，头部 Anna's Archive 1363、Gemini Helium 775、Anthropic Rattle 752、Wix 域名纠纷 712、Muse Glimmer 1.5 676、GTA VI Linux 30fps 619、RTX 3090 跑 Mistral 5 Nano 107.9 tok/s 379。LanceDB 944 行，max date=2026-12-19，策展缺口 0 天。
- 当日摘要（08:03/08:05）与 B站日报（10:00）仍未到点。

### Step 3 选题建议（基于 12-20 Scout 上游）
1. **《Anthropic 造了门新语言 Rattle：把「代码正确」变成机器可验证的数学命题》** ｜ 平台：B站/公众号 ｜ 角度：Rust 启发的形式化验证语言 + HN 752 分热议，对比「AI 写代码靠测试兜底」的思路差 ｜ 素材：`heartbeat/nightly-scout-2026-12-20.md`（The Decoder 22:17 / HN 752）｜ 预估热度：中高（HN 头部 + 独家概念新，需补中文技术解读）。
2. **《单卡 24GB 跑 Muse Glimmer 1.5：Meta 把「本地大模型」的门槛又踩低一格》** ｜ 平台：B站 ｜ 角度：本地推理硬件门槛 + 与 RTX 3090 跑 Mistral 5 Nano 107.9 tok/s 两条实测并列，讲「消费级硬件能到这了」 ｜ 素材：同上（The Decoder 18:00 / HN 676 / 379）｜ 预估热度：高（本地部署话题稳定受众）。
3. **《OpenAI 的「Skydive」让 ChatGPT 看你的屏幕实时操作电脑 —— 这是 agent 还是监控？》** ｜ 平台：B站/视频号 ｜ 角度：agent 接管桌面 + 权限/隐私边界，配合 12-19 的 AI 内容占比跃升线讲「AI 从内容生产走向操作电脑」 ｜ 素材：`heartbeat/nightly-scout-2026-12-20.md`（The Decoder 22:30）｜ 预估热度：中高（争议向，易出评论）。
4. **《周末 arXiv 零新增：为什么 12-18 那次「0 篇」是假的，这次是真的》** ｜ 平台：公众号 ｜ 角度：数据方法向，讲采集窗口语义（submittedDate vs 公告日）——用本管线 12-18 假零→12-19 回补 585 篇的真实事故做例 ｜ 素材：`heartbeat/nightly-scout-2026-12-20.md` + `scout-raw/arxiv-backfill-1216-1217-parsed.json` ｜ 预估热度：低到中（垂类，但差异化强）。

### Step 5 异常清单
- 🟡 429 跨日复发：00:49:48 M3.1-Flash 首发，00:25 后 12 条，12-20 累计 12 条（12-19 全天 115 条）。账号级限流**第 4 天**。建议 owner 充值/降额。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，60.0s，orchestrator main）。Scout 自报 12-19 全天 38 次（12-18 为 35 次）。
- 🟡 Scout 上游自报 🔴：Scout NightOps 00:30 首跑 setup timeout **连续第 3 天**（00:31:30 重试成功）；memory-lancedb-pro 今日 7 次 hook 15s 超时、12-19 全天 189 次 + qwen3:4b 超时 236 次；memory-weekly-audit consecutiveErrors=2；NAS 53G/100%（Scout 口径），比 Life 侧 12-19 读到的 59G 少 6G，趋势向下。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d03h03m，RSS 4.21 GB，CPU 132%。

## 增量 · 00:59 Life NightOps 场

### Step 1 当天产物
- 12-20 第一方产物仍未到点：`reports/news_digest_20261220_*.html`（预定 08:03/08:05）、`reports/bilibili-hot-daily/bilibili_hot_2026-12-20.md`（预定 10:00）均未生成，**非故障**。
- 上游 Scout 12-20 已在 00:37 落盘（7,290 B），本场只读复用；无新增外部抓取。
- 12-19 管线产物维持齐备（摘要 2 份、B站日报 1 份），无回补/重跑。

### Step 2 增量对比
- 无新第一方数据，**不做指标对比**；12-19 读数与 00:52 场一致，不重复。
- 运维侧变化：429 今日累计 **19 条**（00:49:48 首现，最新 00:56:01），较 00:52 快照新增 12 条；`LlmIdleTimeoutError` 仍为 2 次无新增；`context_overflow` 0。

### Step 3 选题建议（补充 00:52 场未覆盖角度）
1. **《Redis 确认 GitHub 被入侵：盗号者拿到了代码签名密钥，这意味着什么》** ｜ 平台：B站/公众号 ｜ 角度：不是普通撞库，而是**签名密钥**失守——讲清「源码托管 + 签名链路」的信任边界，配合 12-19 GitHub 生态安全话题 ｜ 素材：`heartbeat/nightly-scout-2026-12-20.md`（HN 331，Redis confirms GitHub breach）｜ 预估热度：中（安全向，易出技术解读与评论）。
2. **《微软把「后量子加密」截止日提前到 2027 年底：AI 加速了攻防时间表》** ｜ 平台：公众号/X ｜ 角度：把「AI 风险」与「量子安全迁移」串起来；辅以同日 GitLab 支持后量子 SSH 密钥（HN 230）作为行业动作佐证 ｜ 素材：同上（The Decoder 03:14 / HN 230）｜ 预估热度：中（政策+技术交叉，适合深度稿）。
3. **《CockroachDB 新版本要闭源：开源数据库的商业模式又退一步》** ｜ 平台：B站/公众号 ｜ 角度：开发者社区情绪点（HN 419），做「开源基础设施公司为何反复改许可证」的复盘，而非只报新闻 ｜ 素材：同上（HN 419，New versions of CockroachDB are going to be closed source）｜ 预估热度：中高（开发者受众明确）。

### Step 5 异常清单
- 🟡 **MiniMax 429 持续**：12-20 累计 19 条，00:49–00:56 集中出现（M3.1-Flash 首发，深寻 fallback 兜底成功）。账号级限流**第 4 天**，建议 owner 充值或降额。
- 🟡 **memory-lancedb-pro 超时**：00:52–00:59 窗口内 qwen3:4b `extract-candidates` 超时 7 次、`before_prompt_build` hook 超时 2 次；与 Scout 00:37 报告口径一致（今日截至 00:40 已 7 次 hook / 10 次 qwen 超时）。影响 auto-recall，非阻塞。
- 🟡 上游自报延续：Scout NightOps 00:30 setup timeout 连续第 3 天（00:31:30 重试成功）；memory-weekly-audit consecutiveErrors=2；NAS 53G/100%。
- 🟢 `context_overflow` 0；`LlmIdleTimeoutError` 本窗无新增（今日累计 2）。
- 🟢 Gateway pid 144377，uptime 3d03h10m，RSS ~4.1 GB，CPU 132%（持续满载，与既有告警同项）。

## 增量 · 01:22 心跳场

- 无新管线产物（本窗仅本日三份 Life 心跳文件自身在 00:22 / 00:52 被写入）。Life NightOps 01:00 场产出待下窗确认。
- 🟡 429 连续第 2 窗 12 条/窗（00:55 后 12 条），12-20 累计 **24 条**。账号级限流第 4 天。建议 owner 充值/降额。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.9s，触发分钟 02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d03h33m，RSS 4.10 GB，CPU 132%。

## 增量 · 01:52 心跳场

- 无新管线产物。Life NightOps 01:00 场成功（70.5s，delivered 飞书 om_x100b7d5fce1494a0b3ee61eb81231b9），其增量已在文件中（3 条原创选题：Redis GitHub 签名密钥 / 微软后量子加密 2027 / CockroachDB 闭源）。
- 🟡 429 连续第 3 窗 12 条/窗（01:25 后 12 条），12-20 累计 **36 条**。账号级限流第 4 天。
- 🟢 `LlmIdleTimeoutError` 本窗 0 次；`context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d04h03m，RSS 4.01 GB，CPU 132%。

## 增量 · 02:22 心跳场

- 无新管线产物。
- 🟡 429 连续第 4 窗 12 条/窗（01:55 后 12 条），12-20 累计 **48 条**。账号级限流第 4 天。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.8s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d04h33m，RSS 4.00 GB，CPU 132%。

## 增量 · 02:52 心跳场

- 无新管线产物。
- 🟡 429 连续第 5 窗 12 条/窗（02:25 后 12 条），12-20 累计 **60 条**。账号级限流第 4 天。
- 🟢 `LlmIdleTimeoutError` 本窗 0 次；`context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d05h03m，RSS 3.93 GB，CPU 132%。

## 增量 · 03:22 心跳场

- 无 Life 管线产物。旁路：记忆子系统产出 `memory/dreaming/{light,rem}/2026-12-20.md`、`agents/life/memory/dreaming/{light,rem}/2026-12-20.md`、session-corpus 12-17/12-19/12-20（非 Life 管线，未介入）。
- 🟡 429 第 6 窗上行：02:55 后 **17 条**（前 5 窗均 12 条），12-20 累计 **77 条** —— 本日单窗最高。账号级限流第 4 天。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.9s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d05h33m，RSS 3.80 GB，CPU 132%。

## 增量 · 03:52 心跳场

- 无新管线产物。
- 🟡 429 连续第 7 窗（03:25 后 12 条），12-20 累计 **89 条**。账号级限流第 4 天。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.9s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d06h03m，RSS 3.58 GB（本日最低），CPU 132%。

## 增量 · 04:22 心跳场

- 无新管线产物。
- 🟡 429 连续第 8 窗 12 条/窗，12-20 累计 **101 条**（本日破百）。账号级限流第 4 天。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，58.5s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d06h33m，RSS 3.41 GB（延续下行），CPU 133%。

## 增量 · 04:52 心跳场

- 无新管线产物。
- 🟡 429 连续第 9 窗 12 条/窗，12-20 累计 **113 条**（已超 12-19 全天 115 条的势头，同日 04:52 时点）。账号级限流第 4 天。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.7s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d07h03m，RSS 3.46 GB，CPU 133%。

## 增量 · 05:22 心跳场

- 无新管线产物。
- 🟡 429 单窗降至 3 条（连续 9 窗 12 条后首次收窄），12-20 累计 **116 条**。账号级限流第 4 天，仍不判为恢复。
- 🟢 `LlmIdleTimeoutError` 本窗 0 次；`context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d07h33m，RSS 3.39 GB，CPU 133%。

## 增量 · 05:52 心跳场

- 无 Life 管线产物。旁路：`memory/2026-04-15.md` 本窗再次被重写（main agent 记忆流程，非 Life 管线，来源未确认，未介入）。
- 🟢 429 本窗清零（累计仍 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.7s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d08h03m，RSS 3.43 GB，CPU 134%。

## 增量 · 06:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 2 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.9s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d08h33m，RSS 3.49 GB，CPU 134%。

## 增量 · 06:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 3 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.5s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d09h03m，RSS 3.42 GB，CPU 134%。

## 增量 · 07:22 心跳场

- 无新管线产物（当日摘要预定 08:03 / 08:05 双源、B站日报 10:00，均未到点）。
- 🟢 429 连续第 4 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.8s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d09h33m，RSS 3.30 GB，CPU 134%。

## 增量 · 07:52 心跳场

- 无新管线产物（当日摘要 08:03 / 08:05 未到点）。
- 🟢 429 连续第 5 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.9s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d10h03m，RSS 3.43 GB，CPU 134%。

## 增量 · 08:22 心跳场

### Step 1 当天产物
- 当日新闻摘要**两份**（双源再确认）：`reports/news_digest_20261220_080344.html`（20,759 B，系统 crontab `0 8 * * *` → `run_news_digest.sh` 产出）+ `reports/news_digest_20261220_080605.html`（21,269 B，OpenClaw cron job `fe5fa0ce` 再跑一遍脚本产出）。标题集合 28 / 30 条，重叠 **16**。
- 推送核验：邮件 08:03:55 Gmail 成功（30 条，9892890@qq.com / 42194972@qq.com / wlpyc@126.com）；飞书群 `oc_f54afb4bc6f317bdae35af63d2a48926` 落 3 条 —— `om_x100b7d45f8c4c8a8b16ee1e355213d2`（脚本推送 080344）、`om_x100b7d45f05b28a4b1f98d947cf11c1`（cron job 推送 080605）、`om_x100b7d458f8c1ca0b3d41ef85f91d89`（delivery announce 回执）。**文件齐、推送齐，但双源重复推送再现（已持续约 3 周，非今日新增）。**
- B站日报 `bilibili_hot_2026-12-20.md` 预定 10:00，未到点。

### Step 3 选题建议（基于当日摘要实际内容）
1. **《B站六位 UP 主直播让「龙虾」接管真实任务，GitHub 星标逼近 40 万》** ｜ 平台：B站/公众号 ｜ 角度：OpenClaw 这波热度直接落到中文 UP 主直播实测，可做「普通人怎么把 agent 塞进日常」的教程线 ｜ 素材：`reports/news_digest_20261220_080605.html` 头条摘要条目（cron job run 1797725220403 summary 同源）｜ 预估热度：高（已有中文原生案例，素材现成）。
2. **《两个 AI 摘要引擎同一天跑同一份新闻：为什么两份结果差了 16 条重叠？》** ｜ 平台：公众号 ｜ 角度：方法向 —— 脚本侧（Tavily + DuckDuckGo）与 agent 侧（模型自选源）的信源差异，用 28/30、重叠 16 的实测对比讲「AI 摘要可复现性」 ｜ 素材：`reports/news_digest_20261220_080344.html` 与 `reports/news_digest_20261220_080605.html` ｜ 预估热度：低到中（垂类，但可复用为内部方法论）。
3. **《Google 官方出 CLI 工具，正式支持 OpenClaw 读 Gmail 和 Drive：AI 助理的合规入口来了》** ｜ 平台：B站/X ｜ 角度：权限合规化 + 办公自动化落地的实际入口 ｜ 素材：`reports/news_digest_20261220_080344.html`（Google Workspace CLI 条目）｜ 预估热度：中高（工作流向受众明确）。
4. **《两条 OpenClaw 定时任务连续 3 天「首跑 setup 超时」：自动化本身也开始需要 watchdog》** ｜ 平台：公众号 ｜ 角度：自运维向 —— Scout NightOps 00:30 与新闻摘要 08:00 同型失败，暴露 gateway 启动负载偏高（CPU 持续 130%+）｜ 素材：`heartbeat/nightly-scout-2026-12-20.md` 🔴 告警 1 + cron job `fe5fa0ce` run 1797724860116 ｜ 预估热度：低（内部技术向）。

### Step 5 异常清单
- 🟡 **OpenClaw cron job `fe5fa0ce` 08:00 首跑失败**：`cron: isolated agent setup timed out before runner start`，08:01 重跑成功。与 Scout NightOps 00:30 首跑超时同型 —— **setup 超时已连续第 3 天出现在不同 job 上**，指向 gateway 侧启动负载（CPU 持续 130%+、RSS 3.4–4.2 GB）。建议 owner 在非高峰期做一次 gateway 重启观察，或给这些 job 加重试退避。
- 🟡 双源重复推送（每日两份 HTML + 群里 2–3 条）持续约 3 周，属结构性配置问题，按纪律未自行改配置；建议收敛为一个执行源。
- 🟢 429 连续第 6 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.5s，02 分档）；`context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d10h33m，RSS 3.42 GB，CPU 135%。

## 增量 · 08:52 心跳场

- 无新管线产物（B站日报预定 10:00，未到点）。
- 🟢 429 连续第 7 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.5s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d11h03m，RSS 3.55 GB，CPU 135%。

## 增量 · 09:22 心跳场

- 无新管线产物（B站日报预定 10:00，未到点）。
- 🟢 429 连续第 8 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.9s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d11h33m，RSS 3.41 GB，CPU 135%。

## 增量 · 09:52 心跳场

- 无新管线产物（B站日报预定 10:00，未到点）。
- 🟢 429 连续第 9 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.7s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d12h03m，RSS 3.43 GB，CPU 135%。

## 增量 · 10:22 心跳场

### Step 1 当天产物
- **B站日报到位**：`reports/bilibili-hot-daily/bilibili_hot_2026-12-20.md`（7,573 B，10:00:02，匿名模式 top10）。`logs/bilibili-hot-cron.log` 逐项核验：未提供 `BILIBILI_COOKIES` → 匿名模式（仅热门列表，无字幕/AI）；未提供 `OPENROUTER_API_KEY` → 跳过 AI 总结/点评；`BILIBILI_RECIPIENTS` 未设置 → 跳过邮件推送；飞书推送 10:00:03 成功（退出码 0）。
- 当日新闻摘要两份已于 08:22 场核完（邮件 + 飞书双源齐），本场无新增。

### Step 2 增量复盘（12-19 → 12-20，日报 top10 对日报 top10 同口径）
- 总播放 **1,141.8 → 1,191.3 万（+4.3%）**
- 加权点赞 **6.230% → 4.667%（−1.56pp）**；加权收藏 1.753% → 1.055%（−0.70pp）；加权币藏 1.648% → 2.130%（+0.48pp）；加权评论 0.195% → 0.213%（+0.02pp）；加权分享 0.472% → 0.300%（−0.17pp）；加权弹幕 0.131% → 0.867%（+0.74pp）
- 逐条中位：币藏 0.114% → 0.126%；收藏 0.140% → 0.118%
- 最高单条 226.6 → 445.6 万（+96.6%，《凡人修仙传之慕兰之战》第 29 集）
- **两天 top10 零重合**（12-19 十条全部出榜）
- **AI 内容占比回落但仍高位**：12-19 的 5 条 AI（565.0 万 / 49.5%）→ 12-20 明确 AI **3 条 / 196.0 万 / 16.4%**：#1 CZKP《在这个世界上，满10岁时，你会被锁在门外》【AI全民制作人】113.9 万；#2 乐吔chckW7X《小时候我就这样打架》30.2 万（简介自述用可灵 4.5，手写 1w3k 字提示词，成本约 1k5）；#5 LibTV《万妖城怪谈》第五话《天下第一刀》51.9 万（简介注明「本作品使用 @LibTV 的可灵 4.5 Preview 制作」）。另有 #6、#7 疑似 AI 连载但日报无简介佐证，**不计入**。相较 12-18（1 条 / 1.7%），仍处高位。
- 注：可灵 4.5 在同日两条 top10 里出现（#2、#5），且 #5 是 12-19 头部（191.2 万）LibTV 万妖城系列的**续集第五话** —— 系列追更链路成立。

### Step 3 选题建议
1. **《可灵 4.5 一天之内屠了两条 B站 top10：一条 30 万播放、另一条是万妖城续集》** ｜ 平台：B站/公众号 ｜ 角度：把 #2 乐吔chckW7X 自述的「手写 1w3k 字提示词、成本约 1k5、成品率高」和 #5 LibTV 系列片放一起，讲「同一款工具、两种用法（个人即兴 vs 工业化系列）」｜ 素材：`reports/bilibili-hot-daily/bilibili_hot_2026-12-20.md` 第 2 / 第 5 条简介原文 + `bilibili_hot_2026-12-19.md` 第 1 条（万妖城第四话 191.2 万）｜ 预估热度：高（可灵自带话题度 + 有成本数字）。
2. **《万妖城怪谈追更日记：第四话 191.2 万，第五话只剩 51.9 万，热度掉了七成？》** ｜ 平台：B站/公众号 ｜ 角度：系列续集的留存曲线，用 12-19 / 12-20 两份日报的同日数据做首话→续话衰减，并提出「AI 系列剧能不能靠内容留人」的问题 ｜ 素材：`reports/bilibili-hot-daily/bilibili_hot_2026-12-19.md` 与 `bilibili_hot_2026-12-20.md` 的 LibTV 条目（BV1SzUaz1EgB / BV17mUGzzEYD）｜ 预估热度：中（追更受众窄但精准，且能延续 12-19 选题）。
3. **《昨天 top10 零重合，昨天的头条今天就不见了：B站热门榜的换手速度有多快》** ｜ 平台：公众号 ｜ 角度：用连续两天 top10 零重合 + 最高单条 445.6 万替换掉 226.6 万的结构性换血，讲内容消费的「一次性热度」特征；对照 12-19「两天零重合」已连续出现 ｜ 素材：`reports/bilibili-hot-daily/bilibili_hot_2026-12-19.md`、`bilibili_hot_2026-12-20.md` 榜单表 ｜ 预估热度：中。
4. **《B站热门榜的弹幕突然翻了 6 倍：从 0.131% 到 0.867%，是国漫《凡人修仙传》第 29 集在带节奏》** ｜ 平台：B站 ｜ 角度：加权弹幕 +0.74pp 的归因，单条《凡人修仙传之慕兰之战》第 29 集弹幕 64,559 条（占其播放 14.5%），远超其余条目，可做「弹幕驱动的长尾内容」分析 ｜ 素材：`reports/bilibili-hot-daily/bilibili_hot_2026-12-20.md` 第 3 条统计行 ｜ 预估热度：中高（数据反常识，适合做解读型内容）。

### Step 5 异常清单
- 🟡 **B站日报长期缺失两项配置（已持续 3 天以上）**：`OPENROUTER_API_KEY` 未提供 → 日报**至今无 AI 点评**；`BILIBILI_RECIPIENTS` 未设置 → 日报**从不发邮件**，只有飞书群。若属既定设计可忽略；若非，则 12-19/12-20 连续两份日报都缺 AI 点评这一层。建议 owner 明确一次。
- 🟡 `BILIBILI_COOKIES` 未提供 → 日报为匿名模式，仅热门列表，无字幕与更深数据（拿不到项已按纪律标注原因，未编造）。
- 🟢 429 连续第 10 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，~60s，02 分档）；`context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d12h33m，RSS 3.46 GB，CPU 135%。

## 增量 · 10:52 心跳场

- 无新管线产物（当日摘要与 B站日报均已核完）。
- 🟢 429 连续第 11 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.7s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d13h03m，RSS 3.47 GB，CPU 135%。

## 增量 · 11:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 12 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，60.0s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d13h33m，RSS 3.47 GB，CPU 135%。

## 增量 · 11:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 13 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.6s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d14h03m，RSS 3.48 GB，CPU 135%。

## 增量 · 12:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 14 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.7s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d14h33m，RSS 3.53 GB，CPU 135%。

## 增量 · 12:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 15 窗清零（累计 116 条），仍不判为恢复。
- 🟢 `LlmIdleTimeoutError` 本窗 0 次；`context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d15h03m，RSS 3.48 GB，CPU 135%。

## 增量 · 13:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 16 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.9s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d15h33m，RSS 3.47 GB，CPU 135%。

## 增量 · 13:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 17 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.8s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d16h03m，RSS 3.45 GB，CPU 135%。

## 增量 · 14:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 18 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.7s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d16h33m，RSS 3.51 GB，CPU 135%。

## 增量 · 14:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 19 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.7s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d17h03m，RSS 3.57 GB，CPU 136%。

## 增量 · 15:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 20 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.7s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d17h33m，RSS 3.42 GB，CPU 135%。

## 增量 · 15:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 21 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.8s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d18h03m，RSS 3.48 GB，CPU 136%。

## 增量 · 16:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 22 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.9s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d18h33m，RSS 3.42 GB，CPU 136%。

## 增量 · 16:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 23 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.4s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d19h04m，RSS 3.50 GB，CPU 136%。

## 增量 · 17:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 24 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.8s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d19h33m，RSS 3.43 GB，CPU 136%。

## 增量 · 17:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 25 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.9s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d20h03m，RSS 3.42 GB，CPU 136%。

## 增量 · 18:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 26 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.7s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d20h33m，RSS 3.47 GB，CPU 136%。

## 增量 · 18:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 27 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.3s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d21h03m，RSS 3.46 GB，CPU 136%。

## 增量 · 19:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 28 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，60.0s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d21h33m，RSS 3.52 GB，CPU 136%。

## 增量 · 19:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 29 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.9s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d22h03m，RSS 3.52 GB，CPU 137%。

## 增量 · 20:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 30 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.6s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d22h33m，RSS 3.59 GB，CPU 137%。

## 增量 · 20:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 31 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.0s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d23h03m，RSS 3.58 GB，CPU 137%。

## 增量 · 21:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 32 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.6s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 3d23h33m，RSS 3.70 GB，CPU 137%。

## 增量 · 21:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 33 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.9s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 4d00h03m，RSS 3.68 GB，CPU 137%。

## 增量 · 22:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 34 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.5s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 4d00h33m，RSS 3.56 GB，CPU 136%。

## 增量 · 22:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 35 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.8s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 4d01h03m，RSS 3.60 GB，CPU 136%。

## 增量 · 23:22 心跳场

- 无新管线产物。
- 🟢 429 连续第 36 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.7s，02 分档）。
- 🟢 `context_overflow` 本窗 0。
- 🟢 旁路：`memory/2026-04-15.md` 再次被重写（main agent 记忆流程，非 Life 管线）。
- Gateway pid 144377，uptime 4d01h33m，RSS 3.72 GB，CPU 136%。

## 增量 · 23:52 心跳场

- 无新管线产物。
- 🟢 429 连续第 37 窗清零（累计 116 条），仍不判为恢复。
- 🟡 `LlmIdleTimeoutError` 1 次（M2.7，59.7s，32 分档）。
- 🟢 `context_overflow` 本窗 0。
- Gateway pid 144377，uptime 4d02h03m，RSS 3.66 GB，CPU 136%。
