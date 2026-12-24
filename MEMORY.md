# MEMORY.md — Long-Term Memory

_Curated insights from sessions past. Updated periodically from daily notes._

---

## 系统架构

- **Gateway** (2026-11-22 21:52 CST 实测): 端口 18789, **app 2026.10.5 (1b58cb9)** linux 6.6.87.2-microsoft-standard-WSL2, systemd user unit pid 695（11-22 21:38 启动）, RSS 3.56 GB, heap 上限 `--max-old-space-size=4096`
  - 实际安装路径: **NVM** `/home/zhiping/.nvm/versions/node/v26.10.0/lib/node_modules/openclaw`（不是 npm-global）
  - ⚠️ **Gateway service 的 ExecStart 用的是 `/usr/local/bin/node`（→ `/usr/local/lib/nodejs/node-v26.10.0`，独立于 nvm），但 openclaw 包体在 nvm 里** —— 两套 node 同为 v26.10.0，升 Node 时两处都要动 <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
  - RSS 2.7-3.4 GB（heap 上限 `--max-old-space-size=4096`，从 8192 降下来）
  - 前次 (8/28) 记录的 pid 623 / 1.29 GiB 已过时；升级路径见 `.learnings/LEARNINGS.md` 2026-10-03 条目
- **Agents** (openclaw.json `agents.list`, 8 个): main / orchestrator / scout / coder / life / finance / **health** / **work**
  - 大多数用 `minimax/MiniMax-M2.7`，health 用 `longcat/LongCat-2.0`，work 用 `minimax/MiniMax-M3`
- **备份**: 热备份脚本 `~/.openclaw/workspace/scripts/openclaw-backup.sh`（不是 `~/.openclaw-backup.sh`），输出 `/mnt/h/AI/openclaw.zone/WSL/openclaw-YYYYMMDD-HHMM.tgz`
  - **心跳**: `~/.openclaw-backup.heartbeat` (last_run_epoch/last_backup_epoch/status/detail)
  - **强制 tar 兜底**: 距上次备份 >25h (FORCE_TAR_HOURS) 即使无变化也 tar 一次
  - **保留策略 (2026-11-25 ZP 改)**: **份数主闸门 `MAX_BACKUPS=15`**（只保留最新 15 份）+ 天数兜底 `RETAIN_DAYS=90`。原为 `RETAIN_DAYS=30`（按天，日更下≈30 份）。选份数而非天数的原因：备份频率一变（补跑/双触发）份数就超标，而 NAS 空间是硬约束。改动在 `cleanup_old()` 内，已用 20 份合成档验证「保留最新 15、移出最旧 5、天数兜底 0 误伤」。
  - **★ 空间不足自动删最早备份 (2026-12-25 ZP 指令)**: 脚本新增 `evict_oldest_for_space()` + `MIN_BACKUPS_KEEP=3`（保留下限）。空间预检失败时 → 删最旧归档直到够用 → **继续本轮备份**（不再直接放弃）；删完仍不足才告警 + exit 1。**关键：NAS 上 `rm` 只是移入 #recycle 不释放空间 → 必须连带清除回收站里同名副本**（只清自己删的那份，不整站清空）。沙盒实测通过（删最旧/连带清除/下限停手）。提交 0695576f。  - **⚠️ 备份依赖 WSL 开机**：12-22~12-24 备份断 3 天真因是 WSL 未开机（不是空间），WSL 不开则备份链整段静默中断、无告警通道。待议：是否需要 NAS/Windows 侧独立备份。  - **⚠️ 阈值型机制勿误诊**（ERR-20261220-001）：12-17~12-20 我连续两轮把「15 份闸门未生效」写进 ZP 待批清单，实测当前只有 12 份 < 15 阈值 → **闸门按设计不触发**，空间日降 6.2G 是「日增 1 份未到阈值」的预期行为。判据：先读当前值与阈值，再看现象。
  - **⚠️ 空间释放在两处**: NAS 上 `rm` = 移入 `#recycle/`，**不释放空间** → 主脚本删档只搬不还；真释放必须跑 `scripts/nas-recycle-cleanup.sh --execute --days N`（删回收站**内部**文件才真释放）。主脚本与回收站清理是**两条独立链路**，缺一不可。
  - **2026-11-25 实测清理**: 回收站 12 份 / 76.2 GB（10-14 ~ 11-05）已清空，NAS 可用 192G → **269G**（98% → 97%）。生效区当时 9 份 / 57.9 GB（单份均 6.43 GB，较 8 月的 4.3 GB 明显变大）。
  - **兜底副本**: root 分区 `/home/zhiping/openclaw-backups/` 有 7 份 / 42 GB 原生 `openclaw backup create` 归档（与 NAS 解耦），NAS 清理不影响恢复能力。<!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
  - **最近一次**: 2026-08-28 03:00 → `openclaw-20260828-0300.tgz` (4.3 GB), status=ok
- **独立健康检查** (ERR-20260826-001 修复): `C:\Scripts\OpenClawHealthCheck.ps1`
  - Windows 任务计划程序 `OpenClawWSLHealthCheck` 每 6h 运行一次 (用户 Zhiping Wu, Interactive, Limited)
  - 检测项: WSL 心跳 / 最近备份 / WSL 响应 / NDIS LiveDump (24h)
  - 告警: Feishu webhook (凭据读 `\\wsl$\Ubuntu\home\zhiping\.openclaw\openclaw.json`)
  - 日志: `C:\Scripts\logs\openclaw-healthcheck.log`
  - **已知小 bug**: 第 199–202 行 `wsl.exe stat` 输出经 PowerShell 编码转换产生乱码（"stat 备份文件失败: 鲖Bl剉蚫..."），会误报"⚠️ 无备份文件"——脚本仍判定"所有检查通过"。**修复建议**: 调用前设 `[Console]::OutputEncoding = [System.Text.Encoding]::UTF8`，或改用 `wsl.exe -e bash -c "stat --printf='%Y\n'"` 只取 epoch 不取文件名。
- **NightOps 调度**: 2026-10-24 起 9 个 NightOps job 错峰至 **00:30-03:00 CST**（避开 MiniMax Token Plan burst 耗尽窗口 02:00-05:00）
- **cron** (用户 crontab 2026-08-28): 11 行定时任务
  - 备份: `0 3 * * *` (`scripts/openclaw-backup.sh`)
  - Finance A股: `0 9 * * 1-5` (`agents/finance/a_stock_daily.py`)
  - AMAT 报告: `30 21 * * 1-5` + `0 4 * * 2-6` + `30 22 * * 1-5` + `0 5 * * 2-6`（4 次/天）
  - 新闻摘要: `0 8 * * *` (`scripts/run_news_digest.sh`)
  - NightOps / claw-sync / heartbeat: `@reboot` + `30 3 * * *` + `0 * * * *`
- **模型 fallback 链** (`openclaw.json` `agents.entries`, 2026-10-24 05:10 Main 全局收敛) <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
  - **统一链条（2026-10-24 实测，8 agent + defaults 全部相同）**: `minimax/MiniMax-M3.1-Flash` → `minimax/MiniMax-M2.7` → `litellm/GLM-5.3-Flash` → `litellm/deepseek-flash` → `litellm/LongCat-2.0` → `ollama/qwen3:4b-instruct`（末位兜底）
  - `agents.defaults.model`: primary `minimax/MiniMax-M2.7`; `agents.entries.orchestrator`: primary `minimax/MiniMax-M2.7`; **`{scout,coder}`(2 个) primary = `minimax/MiniMax-M3.1-Flash`**；**`{life,finance,health,work}`(4 个) primary = `minimax/MiniMax-M2.7`**（2026-10-31 调整，按近7天活跃度与上下文需求分流）；`orchestrator` primary = `minimax/MiniMax-M2.7`；`main`: 继承 defaults
  - `agents.entries.health` 的 primary 已从 `longcat/LongCat-2.0`(401 无 key) 改为 `minimax/MiniMax-M2.7`
  - **provider 实际列表**: minimax / litellm / ollama / longcat / siliconflow / openrouter（6 个）
  - **provider 状态（2026-10-24 22:00 用 sqlite 真实 key 逐个实测）**: 🟢 minimax(CN) 200/1.23s · litellm@NAS **全通**(M2.7 200/1.12s, deepseek-flash 200/0.60s, LongCat-2.0 200/1.32s, GLM-5.3-Flash 200/5.71s) · siliconflow **200/1.96s**（旧记「30014 key 失效」已证伪）· longcat **200/2.11s**（旧记「401 无 key」已证伪）· ollama 200（qwen3:4b-instruct 0.64s / qwen3.6:27b 30s）· 🔴 **openrouter 402 Insufficient credits（余额 0，唯一真死链）**
  - **唯一可用兜底是本地 ollama**（172.18.160.1:11434）: `qwen3:4b-instruct` 实测 3.0s 出正确内容；`qwen3.6:27b` 只吐 reasoning
  - **认证来源在 sqlite auth profiles**（`state/openclaw.sqlite` `config_machine_state` + `~/.openclaw/agents/*/agent/openclaw-agent.sqlite`），不在 env；`openclaw models status --json` 可查 effective
  - **教训**: 多 Agent 并行改同一份全局配置必须有单一裁决者，否则后写的覆盖先写的（Scout 提 litellm → Orchestrator 移除 litellm → 7/8 agent 首位是死链）
  - **⚠️ M3 系列必须 `thinking=adaptive`**（2026-10-24 22:10 修复并热载）: `MiniMax-M3` / `MiniMax-M3.1-Flash` 服务端**强制** `thinking.type=adaptive`，发 `disabled` 直接 400 (2013)「requires adaptive thinking」。全局 `agents.defaults.thinkingDefault="off"` 会触发它 → 必须在 `agents.defaults.models` 给这两个模型单设 `params.thinking="adaptive"`（per-model 优先级高于全局，resolution order #5 > #6，见 docs/tools/thinking.md）。M2.7 / litellm / ollama 不受影响。备份 `openclaw.json.bak.thinkingfix-20261024-221008` <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->


- **本地工具 REA (Reverse Engineer Anything)**: `rea-agents@6.8.0`（官方 `morluto/rea`, MIT）装在 nvm **v26.12.1** 树；CLI shim `~/.local/bin/rea`；MCP 已注册 codex / claude_code / opencode（配置带 `*.rea.backup` 备份）。nvm default alias 已钉回 26.10.0 防劫持（npmmirror 来源的 v26.13.0 校验失败→隔离 ~/.nvm/.nvm-quarantine，可取回）；npm audit 6 项（2 high: zod 内存 DoS，上游暂无修复版）；原生分析引擎（Ghidra/IDA/Hopper/JADX/Kuna）未配置——JS/Electron/网页分析开箱即用

- **REA 四路逆向引擎 (2026-11-01 配齐)**: Ghidra 12.1.4 (/opt/engines/ghidra/ghidra_12.1.4_PUBLIC, 配 JDK21 /usr/lib/jvm/java-21-openjdk-amd64)、Kuna 1.986 (/opt/engines/kuna/kuna, Apache-2.0)、Hopper 6.6.1 demo (/opt/hopper/bin/Hopper, dpkg)、IDA 上游 ida-pro-mcp 1.4.0 (~/.local/share/rea/ida-pro-mcp, 缺 licensed IDA Pro 本体)。env 写 ~/.profile + ~/.bashrc + gateway.systemd.env + openclaw.json mcp.servers.rea.env。**不设 REA_ANALYSIS_PROVIDER**——多引擎并存时 auto 报 ambiguous，须显式 --provider。上游 ida-pro-mcp main 已是 2.0.0，REA 不认(工具改名)，必须 checkout tag 1.4.0 <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->

## MiniMax Token Plan 配额机制（2026-10-24 22:00 官方文档 + 受控实测） <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->

**⚠️ 核心结论：429 的根因是 Token Plan 5 小时窗口耗尽，不是认证问题。** 认证（API Key）全程有效；配额打满时 MiniMax 返回
`HTTP 429 rate_limit_error` / 「已达到 Token Plan 用量上限 (2056)」，**所有 minimax 模型同时失败**（M2.7 与 M3.1-Flash 报错逐字相同）。
OpenClaw 侧表现为 `models list` 里该模型 `Auth=no` + `authProfiles.state` 里 `cooldownReason=rate_limit` / `failureCounts.rate_limit` 递增——这是**冷却标记，不是缺 key**。

**判定口诀**：minimax 报 429 且 `openclaw models list` 显示 `Auth=no` → 先查 Token Plan 窗口（`mmx quota`），**不要去查 key**。
实测反例：同一天上午 `Auth=no` + 12 次 rate_limit 失败，20:00 窗口重置后 21:55 复测 `Auth=yes`、三模型全 200（0.87–0.94s），**冷却已于 13:26 到期，无需人工干预**。

**配额是单一池，不按模型分桶。** 官方 FAQ 原文：
> Model usage covered by Token Plan shares **one included Token Plan quota** … usage deducts from the included Token Plan quota **according to the corresponding endpoint pricing**.

即：用量条上的「M token」是**按端点价归一化的额度单位**，不是真实 token 数。同一份配额喂不同模型，能换到的真实 token 量差好几倍。

**两个滚动窗口**（2026-10-24 官方 usage-rules）：5 小时滚动（文本/图像/音频等非视频模型）+ 7 天周窗口（所有模型，含视频）。两窗口独立重置，5 小时重置**不**重置周用量；未用完不结转。

### Plus 档 5 小时窗口的真实容量（受控实测反推）

官方只公布百分比、不公布 token 绝对值。2026-10-24 22:00 用「已知 input token 数 → 观察窗口余量百分比变化」反推（CN 标准价）：

| 模型 | 输入 元/百万 | 输出 元/百万 | 缓存读取 元/百万 | 上下文上限 | 5h 窗口可跑 input（区间） |
|---|---:|---:|---:|---:|---:|
| **MiniMax-M3.1-Flash** | 1.00 | 4.00 | 0.10 | 1049k | **≈ 6 M – 25 M tokens** |
| MiniMax-M3 (≤512k 输入) | 2.10 | 8.40 | 0.42 | 1000k | ≈ 3 M – 12 M tokens |
| MiniMax-M3 (>512k 输入) | 4.20 | 16.80 | 0.84 | 1000k | ≈ 1.5 M – 6 M tokens |
| MiniMax-M2.7 | 现行定价页已不单列（旧模型） | | | **205k** | ≈ 6 M – 25 M tokens（与 M3.1-Flash 实测同量级） |

**⚠️ 斜率法在本机不可靠，区间才是诚实答案。** 2026-10-31 做了 4 轮受控反推，斜率从 **61,455 → 246,933 → 177,849 → 141,144 tokens/1%** 大幅漂移，差 4 倍。原因有两个，都是**测量法缺陷**而非配额机制变化：

1. **背景消耗污染**：本机 8 个 agent 的 primary 全是 minimax，本会话自身也是 `minimax/MiniMax-M2.7` → 窗口余量下降 = 我的探针 + 8 个 agent + cron 的**合计**。
   做过空窗口对照（70 秒不发请求）：余量 84%→84%，0% 降幅，说明背景消耗是**间歇突发**（agent 醒来就烧一波）而非持续，与探针窗口是否重叠完全看运气。
2. **服务端 prompt cache 让 usage 失真**：重复内容命中缓存时 `input_tokens` 报成 **1**（而非真实值），但**仍然扣费**。第一轮那批 `round2/3/4 in=1` 就是缓存命中信号 —— 那轮 11% 降幅里有相当部分是缓存读取计费被记在了我头上，导致斜率被严重低估。

**方法论修正**：在「有其他消费者共享同一配额池」的机器上反推斜率，**必须**（a）先做空窗口基线、（b）用**不可缓存的随机内容**（`random.choices` 生成）避免 cache_read 干扰、（c）**加大样本到百分比粒度可分辨**（≥4% 降幅）。否则得到的数字没有意义。
→ 结论：**官方不公布绝对 token 上限这件事不是文档缺失，是设计上就不打算让你用反推法得到精确值**。区间 6M–25M 足够做规划决策，别再引用单一数字。 <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->

**M2.7 与 M3.1-Flash 的实测单价几乎相同**：同一次对照实验（等量随机内容、去缓存）中两者斜率仅差 **0.98x**（251,983 vs 246,933 tokens/1%）。→ **换 M2.7 不省配额**（同一池子、同一量级）。
但实测出两个**真实且重要的差异**：

| 维度 | MiniMax-M2.7 | MiniMax-M3.1-Flash |
|---|---|---|
| **上下文上限** | **205k**（超了报 `400 invalid params, context window exceeds limit (2013)`） | **1049k** |
| `thinking=disabled` | ✅ HTTP 200 | ❌ **HTTP 400**（服务端强制 adaptive） |
| `thinking=adaptive` | ✅ HTTP 200 | ✅ HTTP 200 |
| 实测输出 token | 115（thinking 42） | 260（thinking 175） |

→ **重上下文任务必须留在 M3.1-Flash**；M2.7 适合短上下文的日常 agent。

**换 M2.7 的真实收益是「分散故障域」，不是「分散配额」**：
- M3 与 M3.1-Flash **共用同一把 CN key + 同一个 Token Plan 池**，429 时**同时**失败；M2.7 虽同池但**独立生效**，是唯一能在 M3 系全挂时单独存活的 minimax 模型。
- M3.1-Flash 强制 `thinking=adaptive`；若某次网关误发 `disabled` 会 400(2013)。M2.7 无此约束，是**故障隔离点**。
- 反面成本：M2.7 上下文只有 205k，扛不住长会话；且 M2.7 单价在现行定价页已下架，无法精确折算。

**省钱排序**（对 Plus 档）：① 缓存命中只要 input 价的 1/10（0.10 vs 1.00）→ 长会话固定前缀务必命中；② 上下文控制在 512k 以内（超了 M3 直接变 4.2 元/M）；③ M3.1-Flash 比 M3 便宜 2.1–4.2 倍；④ 简单任务降 thinking 深度（M3 可调，M3.1-Flash 不可）。

### 查用量/余量的三个手段

1. `mmx quota`（最省事，CN key 会自动识别区域）
2. `curl https://api.minimaxi.com/v1/token_plan/remains -H "Authorization: Bearer <key>"` — **CN key 必须打 `api.minimaxi.com`**，打 `www.minimax.io` 会返 `2049 invalid api key`
3. 控制台 <https://platform.minimax.io/console/usage>

返回字段：`current_interval_remaining_percent`（5h 窗口）、`current_weekly_remaining_percent`（周）、`remains_time`（窗口剩余毫秒）。**`current_interval_total_count` / `usage_count` 恒为 0**，只能看百分比。

### 2026-10-24 22:00 实测窗口状态

| 窗口 | 区间 | 剩余 | 百分比 |
|---|---|---|---|
| 5 小时（general） | 10-24 20:00 → 10-25 00:00 | ~2h | 用到 48%（被我为测量消耗） |
| 周（general） | 10-19 00:00 → 10-26 00:00 | ~26h | 🟢 100% |
| 周（video） | 同上 | ~26h | 🟢 100% |

### 排期含义

- ⚠️ **2026-11-28 修正**：5h 窗口是【**对齐整点**】的（00:00-05:00 / 05:00-10:00 / 10:00-15:00 / 15:00-20:00 / 20:00-00:00），**不是「首次使用起算」**。证据：11-27 05:31 → 05:00→10:00 余 65%；11-27 05:50 → 05:00→10:00 余 61%；11-28 05:42 → 05:00→10:00 余 79%。若是「首次使用起算」，11-27 00:30 那波密集使用（429 从 01:38 起）应把窗口锚在 00:00 附近，但 05:31 看到的是**全新**的 05:00→10:00 窗口且余 65%。⚠️ 置信度**高**但非 100%：整点对齐是唯一能同时解释三次观察的模型，但「每天恰好 05:00 首次使用」这一巧合未被排除（视频池 24h 窗口也恰好 00:00→00:00）。  - **推论**：NightOps 排在 00:30-03:00 时，四个任务全部落在**同一个 00:00-05:00 窗口**内 → 是自相争抢（实测 11-27 01:38 起 429 连续全量）。  - **实操**：重活要分散到**不同窗口**，不是错开几十分钟。窗口内余量随用量线性下降，只有跨窗口才是真正的新配额。  - 判据：不要只看「现在通不通」，要看「**在那个窗口内还剩多少配额**」（`mmx quota` 的 `current_interval_remaining_percent`）。
- 官方 15:00-17:30 工作日高峰有**动态限流**（Plus 约支持 3-4 个 agent 并发），与配额耗尽是两回事，别混判。

**附：本地 cost 字段与官方 CN 价不一致**（`openclaw.json` `models.providers.minimax.models[].cost`，只影响 OpenClaw 自身成本统计，不影响服务端真实扣费）：
M3.1-Flash 1/4/0.1 ✅ 与 CN 价一致；M3 记 0.5/2 ❌ 官方 2.1/8.4（≤512k）；M2.7 记 0.3/1.2 ❌ 旧 Global 价。

## 关键方法论教训(2026-10-30)

- **诊断大型进程内存,不要只看 `/proc/<pid>/smaps` 的 `[heap]`**:那只是 glibc 主 arena 的 brk 区,**不是 V8 堆**。V8 堆页是 256KB 的独立 mmap,必须用 `kill -USR1 <pid>` + CDP `Runtime.getHeapUsage` 直读主 isolate。
- **「尺寸恰好等于某个源码常量」可能是巧合**:本轮 `TRAJECTORY_RUNTIME_EVENT_MAX_BYTES = 262144` 与 V8 `kPageSize = 256KB` 完全相等,导致我据此推出「trajectory 事件缓冲」的错误结论。**教训:用常量相等做锚点前,必须先排除「该数值是运行时通用常量」的可能,并做隔离复现实验**。
- **派子代理做独立验证是值得的**:本轮子代理用 inspector 直读推翻了我的结论并补全了 arena 归因,两者交叉验证后才得到可靠结论。
- **「每 X 留一份内存副本」这类假设要先做趋势检验**:会话数零增长而映射 +25% 即可否定。

## Windows 盘(/mnt/c)空间治理(2026-10-31)

| 项目 | 数值 |
|------|------|
| 总容量 | 465G |
| 已用 | 425G |
| **Avail** | **40G (92%)** |

**2026-10-30→10-31 回收 34GB**:
- `Temp/wsl-crashes` **33GB** ← 两个 node 崩溃转储(22.0GB @pid319857 / 13.2GB @pid497240),  **非用户数据**,删前已留证 `memory/2026-10-31-wsl-core-dumps.md`;
- `ima.copilot/User Data.cdp` **1.0GB** ← 10-30 IMA 周任务自我复制的副本(ZP 授权删),原件 6457 文件完好;
- 另清:Temp/Diagnostics、Edge Cache、npm-cache、CrashDumps、Prefetch、DiagOutputDir、IMA 安装残留。

**明确保护未动**:`Temp/D99EBC2B-*/swap.vhdx`(1.6GB,活跃 WSL 交换文件)、`Temp/WSLDVCPlugin/`、`SoftwareDistribution/Download`(373M,需 Windows 管理员)。

**踩坑**:`du`/`find` 在 `/mnt/c` 上极慢(单个目录可 >45s),会让 exec 超时丢结果 —— 统计 Windows 盘必须**逐目录限时**(`timeout 25 du -sh <dir>`),不要递归全盘扫。


## Windows D 盘空间治理（2026-11-02 收官 · M2 试败终局） <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->

### 2026-11-02 收官实况（06:40 · M2 试败后）

- **干净重建完成 + 全系统冻结**：store / catalog（LOCAL+TGT 四个 edb）/ staging 全空；D 盘空闲 **≈345.1GB**（df 346G，口径差 <1G）；`fhsvc=Stopped/Manual`；维护任务 **Disabled**（COM handler 89917B7C-A1A6-11DF-8BF6-18A90531A85A，Principal=LOCAL SERVICE）；四份 Config 冻在 22 项 + `AGE LIMIT/7`（FE=0：`FolderExclude` 未持久化；TGT C2=21 缺 `.agents`，存档瑕疵不修）；无孤儿进程。P2（`BKP X1 20240619` 146.55G / `wzp` 18.9G）未获授权未动。
- **程序化路径正式穷尽（M2 试败收口）**：fhmanagew CLI（提权也 exit=1 零输出 + 180s 孤儿）；fhcfg COM 无 typelib 盲调全 NRE；fhsvcctl Add-Type P/Invoke 调用层 NRE；**maintenance task COM 激活（M2）试败**——任务成功激活（Ready/True/0x0）但 fhsvc ≤20 秒自停（第 4 次复现）、catalog 零产出、UF 恒 22 零回写、BackupLog/WHC 零事件。**官方入口只剩 GUI**（五步清单见 memory/2026-11-02.md）。
- **44 项回写机制（终版）**：推导源 = **文件系统**（catalog 全删窗口照样回写 44 项）；M2 实测 COM 激活后**零回写** → 「COM 激活触发回写」假说未证实，回写触因不再追（成本>收益）。
- **冻结期 ~9GB 消耗已定位**（M2 探针）：= **VSS 影子副本 Allocated 9.53GB**（Used 17.3MB，Max 191GB=40%）；USN journal Max 32MB 忽略；页文件在 C:（43GB）非 D:。**处置待授权（列而不动）**：`vssadmin delete shadows /for=D: /all` 预估回收 ~9.5G——涉还原点，破坏性边缘，须 ZP 点头；是否关 D: 系统保护/压低上限由 ZP 定。

**症状**：`/mnt/d` 曾 100% 满（477G，Avail 0）。根因已查明，P0→P1 清理执行完毕，最终态以顶部「2026-11-02 收官实况（06:40）」为准。

### 根因：File History 保留策略被禁用 + 高频写小文件源目录

`D:\FileHistory\Zhiping Wu\AMD-AI9-X1-HX37\Configuration\Config1.xml` 原为：

```xml
<RetentionPolicies>
  <RetentionPolicyType>DISABLED</RetentionPolicyType>
  <MinimumRetentionAge>365</MinimumRetentionAge>
</RetentionPolicies>
```

**`DISABLED` = Windows 永不清理旧版本**，而 `fhsvc` 每小时（`DPFrequency=3600`）扫一遍源目录，
把每个改动过的文件存成一份新副本 `原名 (YYYY_MM_DD HH_MM_SS UTC)`。两者叠加 → **只进不出**。
放大源：`Documents\Wechat_WZP` 源目录仅 6.41 GB，却备份出 **213.22 GB**（33 倍膨胀）——
微信的 `apm_record/process_duration/*.ts` 等高频写小文件，每小时全量新副本。

### 已执行（P0 → P1 范围内，均已实测验证）

| # | 动作 | 结果 | 状态 |
|:--:|---|---|:--:|
| P0 | 四份配置（LOCAL Config1/2 + TARGET Config1/2）`RetentionPolicyType` → `AGE LIMIT`，`MinimumRetentionAge` → 7 | 服务重写配置时**保留**该字段（已两轮验证） | ✅ |
| P0 | `Wechat_WZP` 剪枝：121,101 份 → keep-2（`C:\Scripts\FileHistoryCleanup.ps1` + `fh-pruner.cs`） | 删 113,960 份，**释放 209.50 GB**，耗时 16s，err=0 | ✅ |
| P0 | 删旧格式区 `Data\$OF`（`fh-of-remove.ps1`，`robocopy /MIR` 788,834 个只读文件） | 释放 ≈ 66 GB，205s | ✅ |
| P1 | 从两侧 `<UserFolder>` 移除 `.ollama`/`.workbuddy`/`.vscode`/`.codex`/`.cache` | **无效 —— 被服务还原**（见下） | ❌ |
| P1 | 17 个源目录加 SYSTEM `Deny ReadAndExecute` | **无效 —— 服务照拷**（见下）；**已彻底回滚**（`denySYSTEM=0`） | ↩️ |
| — | 止血开关：`fh-halt.ps1`（停服务+禁维护任务）/ `fh-resume.ps1`（恢复） | 终态：`fhsvc=Stopped/Manual`、任务 `Disabled`（M2 自动回冻） | ✅ |

**过程态存档（已被 06:40 终态取代）**：彼时 D 空闲 215.3GB、fhsvc Running/Automatic、维护任务 Ready、恢复后 6 分钟零增长——23:23 转入干净重建，store+catalog 整体删除，终态见顶部。
恢复后 6 分钟**零增长**（964,080 文件 / 136.47 GB 恒定）→ catalog 已自洽，不再重播种。

### 三条被实测证伪的手段（详见 `.learnings/ERRORS.md` ERR-20261101-002）

1. **只改 `Config*.xml` 的 `<UserFolder>`** → 服务在维护任务运行时从 **catalog（ESE `.edb`）**
   重建清单并覆写 XML。注册表 `HKLM/HKCU\...\FileHistory` 下只有 `Policies` 与 `RestoreUI`，**无清单**。
   修正：`Config1.xml`/`Config2.xml` 是**配置轮转**，生效的是 Config1，Config2 只是上一版存档
   —— 这解释了"为什么只有 TARGET Config2 保留了我的修改"。
2. **SYSTEM `Deny ReadAndExecute` ACL** → File History 以 `SeBackupPrivilege` +
   `FILE_FLAG_BACKUP_SEMANTICS` 打开源文件，**按设计绕过 DACL**。
   第一轮"零增长"是假象，第二轮 `.ollama` +28.73 GB（整份重传）推翻了它。
   **ACL deny 对备份类服务（VSS/Windows Backup/File History）一律无效。**
3. **手工删 store 里的版本文件** → `DISABLED` 策略下 catalog 期望保留全部历史版本，
   缺失文件被视为"待补传" → **全量重播种**。实测：`.cache` 源目录自 6-15 起 0 改动仍被整目录重拷；
   `.ollama` 35 个文件 28.73 GB 整份重传；Wechat_WZP 剪到 7,141 又回到 8,581。
   **手工删 = 绕过 catalog，只会让情况更糟。**

→ **唯一正确止血手段是改保留策略，让 Windows 自己按策略删。**
→ **排除目录的唯一可靠入口是 catalog，命令行不可达**（`fhmanagew.exe` 无 CLI 参数、注册表无清单）
→ 若必须排除，只能走 GUI（控制面板 File History）或接受现状。

### Store 现状（历史快照 2026-11-01 清理前；23:23 重建已整体删除，仅存档）

| 目录 | 文件数 | 占用 | 超 7 天版本 | 7 天内版本 |
|---|---:|---:|---:|---:|
| `.ollama` | 181 | **67.81 GB**（源仅 28.73 GB） | 108 | 73 |
| `.workbuddy` | 669,866 | 25.29 GB | 601,981 | 67,885 |
| `Downloads` | 195 | 19.24 GB | 146 | 49 |
| `Documents` | 13,813 | 8.17 GB | 11,653 | 2,160 |
| `.vscode` | 25,597 | 6.89 GB | 18,959 | 6,638 |
| `$OF` | 112,512 | 3.00 GB | 0 | 112,512 |
| `.chromium-browser-snapshots` | 522 | 1.47 GB | 261 | 261 |
| `.cache` | 52,083 | 1.27 GB | 32,421 | 19,662 |
| `.codex` | 19,447 | 0.87 GB | 14,561 | 4,886 |
| `.antigravity` | 2,678 | 0.68 GB | 1,804 | 874 |
| `scoop` | 4,749 | 0.53 GB | 4,749 | 0 |
| `node_modules` | 44,542 | 0.44 GB | 43,959 | 583 |

**待观察**：全局 741,600 个版本文件名内时间戳 > 7 天。AGE LIMIT 是否真能让服务自行回收，
需等下一次维护轮（`fhsvc` 每小时）后比对 `fh-scan` 的 `verOld` 计数。
**在 `verOld` 明显下降前，不要再手工删 store 文件**（会触发重播种，见上）。

### 工具与钩子（全部在 `C:\Scripts\`）

- `fh-scan.cs` / `fh-scan-run.ps1` — C# 全量存储扫描（秒级）
- `fh-analyze.ps1` — 版本分组统计（按 `Dir|Identity` + 文件名内时间戳配对，`.crc` 不能按扩展名分组）
- `FileHistoryCleanup.ps1` + `fh-pruner.cs` — keep-N 剪枝（外部 C#，避免 PS 与参数名冲突）
- `fh-of-remove.ps1` — 删 `Data\$OF`（`robocopy /MIR` 清只读属性）
- `fh-halt.ps1` / `fh-resume.ps1` — 止血开关，输出含**回滚命令**
- `fh-monitor.ps1` — 60 分钟监测（每 5 分钟扫一次，输出 D 盘空闲 + 关键目录）
- `fh-acl-revert.ps1` — 回滚无效的 ACL 改动
- 钩子挂在 `C:\Scripts\CheckAPNetwork.ps1` 的 `ResetAPNetwork` 计划任务（管理员上下文），**按退出码写 marker**

### 注意事项（给未来的自己）

1. ⚠️ **`fhsvc` 以 LocalSystem 运行**，用 `SeBackupPrivilege` 绕过 DACL —— 不要试图用权限排除目录。
2. ⚠️ **版本文件的 `LastWriteTime` 保留源文件 mtime**，判断"是否新写入"必须看**文件名内的时间戳**；
   用 `LastWriteTime` 判断曾得出"90 秒未产生新版本"的错误结论。
3. ⚠️ **`.crc` 伴生文件只对部分文件存在**，必须按 `Dir|Identity` + 时间戳配对，不能仅按扩展名分组。
4. ⚠️ **PowerShell 5.1 读无 BOM `.ps1` 会按 ANSI/GBK 解释中文** → 新脚本保持纯 ASCII，或显式 UTF-8 BOM。
5. ⚠️ **`/mnt/c`、`/mnt/d` 上 `du`/`find` 极慢**（单目录可 >25s）→ 统计必须用 Windows 侧 PowerShell/C#。
6. ⚠️ `D:\APNetwork`（含 `WinDivert64.sys`）是代理隧道依赖 —— **删 D 盘任何东西前确认别碰它**。
7. ⚠️ **P2 未获授权，未执行**：`D:\BKP X1 20240619`（146.55 GB 整盘镜像）、`D:\wzp`（18.90 GB）。
8. **NAS `/mnt/h` 也只剩 148 GB / 98%** —— 这是下一个会爆的地方，不要往 NAS 塞清理出来的东西。
9. **回滚命令**：`Start-Service fhsvc; Set-Service fhsvc -StartupType Automatic` +
   `Enable-ScheduledTask -TaskPath '\Microsoft\Windows\FileHistory\' -TaskName 'File History (maintenance mode)'`

**连带影响检查（已做，均正常）**：
- 代理隧道 `http://172.18.160.1:25017` → `wx.qq.com` HTTP 200 / 0.209s ✅
- WSL 写 `/mnt/d` ✅ 正常；备份脚本目标 `/mnt/h` ✅ 正常（NAS 空间紧张）
- `Wechat_WZP` **源目录完好**：32,713 文件 / 6.411 GB（删的只是 D 盘副本）

## 持续性风险

| 优先级 | 问题 | 首次发现 | 状态 |
|:------:|------|:--------:|------|
| P0 | **WSL 网络架构: 禁用 Mirrored 模式** — Mirrored + WinDivert (APNetwork) + Windows Update 三方冲突 → NDIS 崩溃 → OpenClaw 失联 | 2026-08-26 | ✅ 已切回 NAT+dnsTunneling+autoProxy，永久禁用 Mirrored |
| P0 | **备份连续性监控缺失** — NightOps 也在 WSL 里跑，WSL 死了连备份检查都没人做；需外部健康检查 | 2026-08-26 | ✅ 已修复 (2026-08-26 11:25): 备份心跳文件 + Windows 任务计划程序独立检查 + 飞书 webhook |
| P1 | ~~**GitHub token 无效**~~ — 2026-10-30 实测 `git ls-remote` / `git push` **凭据可用**，推送成功；`gh auth status` 未复测 | 2026-08-13 | 🟢 git push 可用；`gh` CLI 仍待验 |
| P1 | openclaw-zero-token 项目基本停滞（最近 commit 2026-08-08 docs, 实质改动 7/30 之前）；是 **shell+python** 项目，**没有 package.json / package-lock.json**（MEMORY 之前关于 npm audit 的说法不成立） | 2026-07-31 | 🟡 未推进 |
| P1 | browser.py:41 bare except | ~2026-04 | 🔴 未修复 |
| P1 | memory-lancedb-pro 落后 upstream **104 commits**（已重新核对, 2026-08-28） | 2026-07-31 | 🔴 未注册, 持续积累 |
| ~~P1~~ | ~~WeChat DNS `EAI_AGAIN` 持久化问题~~ | 2026-08-13 (cron 报告) | ✅ 2026-10-24 复测不复现：5 个微信域名 DNS 解析正常、TCP 全通、HTTPS 0.17–0.38s | <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
| P0 | **PROXY DOWN 127.0.0.1:25017** — `curl http://127.0.0.1:25017/` Failed to connect, 无 proxyon 进程，2026-08-27 发现；导致 `git fetch origin` 失败（memory-lancedb-pro 同步受阻）。**注意：`172.18.160.1:25017` 是通的**（根路径 404 属正常，实测能代理 wx.qq.com 200/0.28s），微信通道用的是后者，不受影响 | 2026-08-27 | 🔴 Main 未处理（仅影响 git fetch） | <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
| P2 | Coder 最近 code_report 停留在 **2026-07-30**（29 天没更新）；orchestrator 标"08-27 cron 恢复"但实际产物未刷新 | 2026-08-28 | 🟡 待核查 |
| P1 | **Gateway RSS 13.7GB 根因已定位(2026-10-30)** — 活体 inspector 实测:**V8 堆 heapUsed 3.90GB / heapTotal 4.06GB (达 --max-old-space-size=4096 上限的 96%)** + **约 9GB 是 glibc 每线程 arena 碎片棘轮**(209 个 64MB arena,rw 已提交 8.8GB)。那 17400+ 个「恰好 256KB」匿名段 = **V8 堆页**(256KB=kPageSize,隔离复现已证实)。**「每会话一份内存副本」已被否定**:10/26→10/30 会话数零增长而映射 +25%,比例吻合系巧合。驱动源 = 线程 churn(87 个 `tokio-runtime-w` 来自 LanceDB 插件的 Rust 线程池)。重启后 A/B 验证:arena 数 209→202(几乎不变)但 arena 内 rw 8824→1943MB(↓78%)→ 证实是**碎片未归还**而非 arena 耗尽。**最佳一刀**: `MALLOC_ARENA_MAX=2` 写进 `~/.openclaw/gateway.systemd.env`。**附带病灶**:memory-lancedb-pro 的 `memories.lance/_versions` **6.9GB vs data 164MB**(磁盘侧同病根)。终版报告 `memory/2026-10-30-gateway-rss.md` | 2026-10-30 | 🟢 根因已定位;**`MALLOC_ARENA_MAX=2` 已预置到 `~/.openclaw/gateway.systemd.env`(2026-10-31),等下次重启生效**;systemd 加载已实测验证 || P0 | **MiniMax M3 系列 thinking 载荷不兼容** — `MiniMax-M3` / `MiniMax-M3.1-Flash` 服务端强制 `thinking.type=adaptive`；全局 `agents.defaults.thinkingDefault="off"` 让 OpenClaw 原样发 `disabled` → 400 (2013)，表现为「飞书通道报错」实为模型层。放大器：会话级 `modelOverride` 会禁用配置里的 fallback 链（`configured fallbacks disabled by user model override`）→ 无兜底 | 2026-10-24 21:54 | ✅ 已修复 (22:10): per-model `params.thinking=adaptive` + 网关热载（revision 8），修复后 `requires adaptive` 计数=0 <!-- project: github.com/zpzpzp72/openclaw-backup-scripts --> |
| P1 | ~~OpenClaw 升级被 Node 版本卡住（2026-10-31 实测）~~ → **2026-11-22 复核：门槛已解除，可直升** — 10-31 时 npm latest=2026.10.9，其 `engines: node >=24.22.1 <25 || >=26.12.1`（eMudhra 证书补救）把本机 v26.10.0 挡在门外。**上游自 10.10 起把该门槛放宽回 `>=24.16.0 <25 || >=26.1.0`**（11.1–11.6 全为此区间）→ 本机 v26.10.0 **满足**，不必升 Node。现 latest=**2026.11.6**（extended-stable 2026.10.33 / beta 2026.11.10-beta.1）；11.1/11.2/11.3/11.4/11.6 均声明「patch release with no new features」，11.3=安全发布，11.5=大版本（standalone build + 实验性 AOT + Code Mode 解释器）。updater 守卫仍在（11.1：staging 前检查目标 Node 要求，不满足就停下并保留当前 Gateway）。存量待处理：weixin 插件 `plugin-sdk/infra-runtime` 导出缺失、memory-lancedb-pro 为本机副本需自行核对、C: 仅剩 11G。详见 memory/2026-11-22.md | 2026-11-22 | 🟢 可升，等 owner 发 `/update` | <!-- project: github.com/zpzpzp72/openclaw-backup-scripts --> |
| P1 | **MiniMax 429 根因 = Token Plan 5h 窗口耗尽**（非认证问题）— 配额单池按端点价扣减；M3.1-Flash 5h 满额 ≈6.1M input tokens / M3(≤512k) ≈2.9M / M3(>512k) ≈1.5M；耗尽时所有 minimax 模型同时返 429(2056)「已达到 Token Plan 用量上限」，OpenClaw 侧表现为 `Auth=no` + rate_limit 冷却（**是冷却不是缺 key**）；5h 窗口重置后自动恢复，无需改 key。查余量用 `mmx quota` 或 `api.minimaxi.com/v1/token_plan/remains`（CN key 别打 www.minimax.io） | 2026-10-24 | 🟡 配额管理问题，非故障；已被 8 个 agent 的 M3.1-Flash primary 放大（6/8 agent） | <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
| P1 | **D 盘 100% 满（2026-11-01 实测，根因已定位未删）** — `D:\FileHistory` 占 351.72 GB：`fhsvc` 每小时备份 `C:\Users\Zhiping Wu`，而 `Config1.xml` 的 `RetentionPolicyType=DISABLED` **永不清理旧版本** → 单调累积；`Documents\Wechat_WZP` 源仅 6.41 GB 却备份出 213.22 GB（33 倍膨胀，2026-08 单月 8.4 万副本）；`Data\$OF` 旧格式区另有 65.96 GB。另有 `BKP X1 20240619` 146.55 GB（静态）、`wzp` 18.9 GB。**清理前必须先改保留策略 + 停 `fhsvc`，且不能手删 Data 下的文件（会损坏 `Catalog*.edb` 索引）** | 2026-11-01 | 🟡 根因已定位、方案已列，**待 ZP 拍板执行**（助手未删任何文件） | <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
| P2 | **APNetwork + WinDivert 稳定性** — 已确认 NDIS dump 仅观察到 1 次（2026-08-18 14:26），"每月数十次崩溃"无证据；WinDivert64.sys 时间戳 2022-09-20（很久没更新）；主要风险是三方共存而非高频崩溃 | 2026-08-26 | 🟢 切 NAT 后未复发，保留"未来 NDIS 更新时可能再触发"的观察 |
| P0 | **public 仓库入库前无凭据扫描闸门** — `zpzpzp72/openclaw-backup-scripts` 是 **public**；`c9353413` 把 `.backups/`（含 `appSecret`/API key 明文 + 434MB sqlite）误收进去，靠 filter-branch 改写历史才清除 | 2026-10-30 | 🟡 已清除 + 加 .gitignore；**仍需 pre-push 扫描 skill**（NightOps v28 议题4 列为最高优先级） |
| P0 | **WSL 失联 5 天根因 = `StartWSL2` 任务缺省 72h `ExecutionTimeLimit`** — 该 keeper 任务 (`wsl.exe -d Ubuntu --exec /bin/sleep infinity`) 2026-11-14 20:06:24 启动后跑满 72h 于 **11-17 20:06:24** 被 Task Scheduler 终止（`lastResult=267014`=0x41306=`SCHED_S_TASK_TERMINATED`），15 秒后 20:06:39 发行版收到 poweroff 请求走**有序关机**（非 OOM/崩溃）。该任务**只有 LogonTrigger**，期间无新交互式登录 → WSL 再未被拉起，**停了 5 天 1.5 小时**（11-17 20:06 → 11-22 21:38）。已修：XML 注入 `<ExecutionTimeLimit>PT0S</ExecutionTimeLimit>`（备份 `C:\Temp\StartWSL2.xml.bak-20261124`）+ 重新注册并拉起 keeper（PT0S 已回读验证）。**⚠️ 仍只有 LogonTrigger**：会话不断则 keeper 死后无自愈 | 2026-11-24 | 🟡 已修主因，自愈兜底待补 | <!-- project: github.com/zpzpzp72/openclaw-backup-scripts --> |
| P1 | **备份 tar 未排除 `workspace/.git`(200M) 与 `workspace/.backups`(434M)** → 每晚白背 634MB | 2026-10-30 | ✅ 已加 exclude（文件保留本地，仅不进归档） |
| (已合并) | ~~Coder Codex/Arcee/Kimi 三模型全败~~ — 2026-08-08 报告已过期 20 天，未重测；如需查证需单独跑 Coder probe | 2026-08-08 | ⏸️ 暂搁置 |

## Git 状态 (2026-10-30 收口后)

| 分支 | 状态 |
|------|------|
| `feature/hot-backup` | ✅ **已与 origin 完全同步**（`cff8db5d`, 2026-10-30 00:30）。远程 `https://github.com/zpzpzp72/openclaw-backup-scripts.git`,分支 `feature/hot-backup` |
| `feature/backup-script` | 仍停在 1e3cc687(2026-03-27)，未动 |

**⚠️ 该仓库是 PUBLIC**（`private: false`, `visibility: public`）→ 任何入库内容都可能公开可读，
**入库前必须做凭据扫描**。2026-10-29/30 已在 `.backups/` 里发现 `appSecret` / API key 明文并清除了（见下）。

### 2026-10-29~30 工作区收口（未提交 118 条 → 0）
- **`.gitignore` 新增**：`.backups/`、`*.bak-*`、`openclaw-workspace-state.json.migrated.*`、
  `heartbeat/cache/`、`reports/*.html`、`reports/*_chart.png`、`heartbeat-state.json`、
  `memory/.dreams/session-corpus/`、`DREAMS.md`、`agents/orchestrator/Tomorrow_Action_Plan_*.md`
- **6 个 `agents/*` 目录是独立 git 仓库**（不是本仓库内容）：`coder`→M365_Copilot_Playwright_Proxy.git、
  `finance`→/home/zhiping/a-stock-daily-report、`health/life/scout/work`→空仓库(无 commit) → 已忽略
- **嵌套 gitlink 已移除**：`amat-stock-report`、`skills/{ashare-ai-strategy-analyst,stock-report}`、`wechat-cli`
- **双文件名修复**：`c9353413` 引入的 `"memory/nightly-main-2026-10-27.md nightly-main-2026-10-29.md"`（本地已有正确单文件版）

### 🔴 push 失败真因（2026-10-30，已解决）
`git push` 反复失败（卡在 `POST git-receive-pack`,116MB POST 被远端断开）→ **不是网络/代理/chunked 问题**
（curl 实测 chunked 与 normal POST 均 0.69s 返 401；`ls-remote` 正常）。真因是待推 pack 内含
`.backups/doctor-fix-20261019-011140/` 的 8 个 sqlite 备份（**434MB**，单文件最大 214.5MB）。

修复：`git filter-branch --index-filter` 改写**未推送段**（12 commit）剔除 `.backups/` 与 `reports/*.html`
→ 待推 blob **459.6MB → 10.0MB**，push 立即成功。远端完整历史 1142 对象已扫描 → **凭据命中 0**。
安全 tag `safety/pre-backups-purge-20261030-001127` 保留原历史可回滚。

**未提交文件** (2026-08-28 13:45, `git status --short`):
- Modified (8): `.learnings/ERRORS.md`, `MEMORY.md`, `agents/orchestrator/{AGENTS,DIRECTIVE,HEARTBEAT,IDENTITY,SOUL}.md`, `agents/orchestrator/output/Tomorrow_Action_Plan.md`, `scripts/openclaw-backup.sh`
- Untracked (14): `.graphify_new_extract.json`, `.learnings/LEARNINGS.md`, `AGENTS.md`, `HEARTBEAT.md`, `IDENTITY.md`, `SOUL.md`, `TOOLS.md`, `USER.md`, `agents/{coder,finance,health}/`（这些是 BOOTSTRAP 新建, 之前未入库）

> 前次记录"未提交 3 个文件"严重低估。

## NightOps 窗口

- **时间**: Mon-Fri 00:30-03:00 CST（2026-10-24 起，原 21:30-23:30）
- **规则**: 检查在此窗口内；不在则静默 `HEARTBEAT_OK`
- **检查项**: 邮件、天气（若外出）、日历（2h内）
- **优化提议规则（2026-10-24 ZP 要求）**: NightOps 讨论中发现更优的优化方式（网络/系统/配置类）→ 先列方案要点提醒 ZP 确认，不擅自实施

## 关键发现

- **Jina AI 网络被封**: 使用 SiliconFlow BAAI/bge-m3 替代 jina-embeddings-v5-text-small
- ~~Gateway RSS 3.5 GiB~~ — 2026-08-28 实测 ~1.29 GiB；之前记录是错的（可能是别的主机或 RSS 被误读）
- ~~NightOps 误报: MEMORY.md 检查路径为根目录~~ — 这条**未查到出处**，实际 MEMORY.md 一直在 workspace 根（`~/.openclaw/workspace/MEMORY.md`），不存在路径误报问题。可能是别人误传。
- **WSL 11 天失联事件 (2026-08-15 → 2026-08-26)** — 详见 ERR-20260826-001
  - **根因**: WSL Mirrored + APNetwork/WinDivert + Windows Update 三方冲突，2026-08-18 14:26 NDIS.SYS LiveDump (BugcheckCode 350)
  - **修复**: `.wslconfig` 改为 `networkingMode=nat` + `dnsTunneling=true` + `autoProxy=true`，`wsl --shutdown`
  - **教训**: WSL Mirrored 模式脆弱；备份连续性检查缺失；NightOps 自检不独立
- **取证证据** (2026-08-26 定位):
  - NDIS dump: `C:\Windows\LiveKernelReports\NDIS\NDIS-20260818-1426.dmp` (1.9MB) — 含 WinDivert64.sys 加载记录
  - WER 报告: `C:\ProgramData\Microsoft\Windows\Wer\ReportArchive\Critical_10.0.26100.9156__306dad...bcd9900d-5964-42f0-b88d-52fb46ecfec9\Report.wer` — TiWorker.exe 失败详情
  - VSS 快照恢复 .wslconfig 历史: `\\?\GLOBALROOT\Device\HarddiskVolumeShadowCopy{5-18}`
  - Kernel-LiveDump evtx: 2026-08-18 06:26 NDIS crash 全记录
  - 备份跳点验证: `/mnt/h/.../openclaw-*.tgz` 列表中 8/15 → 8/26 09:43 间隔 11 天，与 NDIS dump 时间窗口高度吻合
- **NDIS dump 关键发现**: WinDivert64.sys (`D:\APNetwork\data\flutter_assets\sdk\WinDivert64.sys`) 与 WSL Hyper-V Virtual Switch + WFP filter 同时加载。NDIS 崩溃时三方共存
- **APNetwork Monitor 日志铁证**: 8/16 00:59 后 APNetworkMonitor 自己静默了 4 天；8/20 21:59 恢复时记录外网仍不通；8/21 16:14 APNetwork 重启恢复外网，但 WSL Mirrored 桥已永久断
- **当前 .wslconfig (2026-08-26 修复后, 2026-08-28 验证仍然如此)**:
  ```
  [wsl2]
  networkingMode=nat
  dnsTunneling=true
  autoProxy=true
  ```
  WSL 内 DNS: `10.255.255.254` (Hyper-V DNS proxy)

## 网络自检结论 & 经验（2026-10-24）

- **隧道健康信号**: APNetwork 适配器 Up + google generate_204 返 204 + 出口 IP 非空（当前 207.174.28.79）+ `@198.18.0.1` fake-ip 应答；DNS 污染标记 = 解析出 31.13.x 段 <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
- **提权约束**: ap_network 由 Start_APNetwork 任务提权启动，WSL interop 杀不掉（拒绝访问）→ 一切 kill/修复走 ResetAPNetwork 任务（RunLevel=Highest，15min 周期）内嵌钩子 <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
- **自愈脚本组**（C:\Scripts\）：CheckAPNetwork.ps1（监控+快速路径+钩子）/ NetRepair.ps1（-OnlyIfBroken 幂等自愈，健康即跳过，已实渨验证）/ NetHarden.ps1（BlockInbound 默认关） <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
- **教训**: 加固时 Restart-NetAdapter 会摔断隧道（10:33/10:36 两次重启 → 断网）→ NetHarden 必带 -SkipNicRestart，重启 NIC 后须跑 NetRepair 重建隧道；BlockInbound-* 当时并非断隧道元凶但已全部删除并默认不创建（fw-clean 钩子，标记 net-clean.done） <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
- **分流现状**: APNetwork 本就分流（isFullRoute=false；腾讯系/微博/中国区 IP 直连，其余走隧道；规则服务端下发，客户端无 dns/doh 键）。实测：facebook→fake-ip 198.18.0.177→200；baidu→真实 IP 183.2.172.177 直连；国内出口 118.112.96.162 / 国际 207.174.28.79 <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
- **DoH 结论**: WSL 不启用 — 阿里 DoH JSON 35-41ms vs UDP 16ms vs 当前系统解析 6-8ms；加密 DNS 会绕过 fake-ip 反而破坏分流；手动核对工具 `curl "https://223.5.5.5/resolve?name=x&type=A"` <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
- **WSL DNS**: /etc/systemd/resolved.conf.d/99-wsl-dns.conf（DNS=119.29.29.29，Fallback 10.255.255.254），实测 6-8ms（原 35-40ms）；备份后缀 .bak-20261024-103134 <!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->

## 飞书集成

- **频道配置** (`openclaw.json` `channels.feishu`, 2026-08-28 验证 keys): `appId`, `appSecret`, `enabled`, `connectionMode`, `dmPolicy`, `groupPolicy`, `requireMention`, `groupAllowFrom`
  - **没有 `doc_id` 字段**。飞书集成是 IM (im/v1/messages) 不是 Doc API；上次的"待补 doc_id"是误记
- **推送目标 chat**: `groupAllowFrom[0]` = **Openclaw 日报推送群** (`oc_f54afb4bc6f317bdae35af63d2a48926`)
- **备份日志推送脚本**: `~/.openclaw/workspace/cron-scripts/send-backup-log-feishu.py` — 从 `channels.feishu.{appId, appSecret, groupAllowFrom[0]}` 读凭据，POST `https://open.feishu.cn/open-apis/im/v1/messages?receive_id_type=chat_id`
- **凭据保护**: `OpenClawHealthCheck.ps1` 也读同一个 `\\wsl$\Ubuntu\home\zhiping\.openclaw\openclaw.json`，绝不硬编码
- **独立告警 chat**: PS 脚本里 `$FeishuChatId = 'oc_f54afb4bc6f317bdae35af63d2a48926'`（与 groupAllowFrom[0] 一致）
- 2026-08-12: `tenant_access_token + GET /im/v1/chats` 验证通过；脚本可跑（依然可用, 2026-08-28 复核）

---

_Last updated: 2026-11-24 17:05 CST (新增：WSL 失联 5 天根因＝StartWSL2 任务 72h ExecutionTimeLimit，已修 PT0S；健康检查飞书告警自 10-19 起因 appSecret 改 SecretRef 而全哑（44 次失败），已修 SecretRef 解析并实测 token code=0)_

## 配额池与 fallback 链（2026-11-28 实测固化）

### 独立配额池清单（经 LiteLLM 代理实测，2026-11-28 05:50）

| 模型 | 上游 | 池 | 实测 |
|---|---|---|---|
| `litellm/deepseek-flash` | api.deepseek.com | **独立** | 200 / 243ms / ctx 1000k |
| `litellm/LongCat-2.0` | api.longcat.chat | **独立** | 200 / 1630ms / ctx 1024k |
| `litellm/Step-3.5-Flash` | api.siliconflow.cn | 独立 | 🔴 403 Model disabled |
| `litellm/Kimi-K2.7` | api.siliconflow.cn | 独立 | 🔴 402 余额不足 |
| `litellm/GLM-5.3-Flash` | api.siliconflow.cn | 独立 | 🔴 402 billing |
| `litellm/MiniMax-*` | api.minimaxi.com | **与 minimax/ 直连同池** | 200 但配额共享 |

→ **换 litellm 前缀不解决 MiniMax 配额问题**（同一把 key、同一 Token Plan 池）。要避配额必须换上游。

### ★ 会话的 contextTokens 会被「最后一次跑过的模型」钉死

- 现象：11-26 news-digest 那轮 fallback 落到 `ollama/qwen3:4b-instruct`(ctx 8192)，该 cron 会话的 ctx 被**永久写成 8192**；之后即便把模型换回大的，旧会话仍按 8192 算预算 → 输入 12903 > 8192 → 必然 `Context overflow`，且反复发生。
- **修法是删会话，不是改模型**：`openclaw sessions delete --agent <id> --yes <key>` → 新会话按新模型重建 ctx（实测 8192 → 204800）。
- **推论：fallback 链末位放小上下文模型不是兜底，是定时炸弹** —— 它不仅让本轮失败，还永久污染该会话后续所有轮次。
- 检测：`scripts/session-health-checker.py` 的 `pinned_ctx_sessions()`（ctx<=32768 即报警）。

### 诊断活动本身会消耗被诊断对象的资源

- 11-27 05:31-06:59，`agent:main:main`（即助手自己，runtime model=minimax/MiniMax-M3）单独跑了 **210 次 MiniMax-M3**（其中 41 次 429），把 08:00 news-digest 的配额池提前烧光 → news-digest 429 → stall → abort。
- **当排查者与被排查对象共享同一配额池时，排查行为本身就是扰动源。**

### cron 环境陷阱

- `openclaw` CLI 在 `/usr/local/bin/openclaw`，**cron 默认 PATH 是 `/usr/bin:/bin`**，不含它 → 定时脚本里调 `openclaw` 会静默 rc=127。
- 已在 `scripts/session-health-check.sh` 显式 `export PATH=/usr/local/bin:/usr/bin:/bin:...`。
- 配套判据：检查器必须区分「取到数据且无风险(0)」「取到数据有风险(1)」「取不到数据(2)」，**绝不能把空数据报成 OK**（见 ERR-20261127-007）。

### 每日只读体检

- crontab `0 7 * * *` → `scripts/session-health-check.sh` → 日志 `logs/session-health.log`（保留 30 天），**不消耗模型 token**。
- 覆盖三类「不报错直到爆」的故障：会话 ctx 被钉死 / fallback 链末位小上下文 / agent lease 失效。

---
## 审计日志 (Audit Trail)
- **2026-11-28 06:20** — 修正 MEMORY「5h 窗口从首次使用起算」→ 实际**对齐整点**（三次实测 05:00→10:00）；固化独立配额池清单（deepseek-flash / LongCat-2.0 才真独立）、**会话 ctx 会被最后一次模型钉死**（修法=删会话非改模型）、**诊断自身消耗被诊断对象的配额**（我自己烧掉 210 次调用）、cron PATH 陷阱（openclaw 在 /usr/local/bin）；新增每日只读体检 crontab 07:00（rc=0/1/2 三态，杜绝假阴性）；`.learnings/ERRORS.md` 补 ERR-20261127-001~007。

- **2026-08-28 13:50** — 全面校验 MEMORY.md，修正：
  - Gateway pid/RSS 写死值（实际 pid 623, RSS 1.29 GiB）
  - Agent 列表漏掉 health/work
  - 备份脚本路径错误
  - GitHub token 重复条目
  - openclaw-zero-token "package-lock.json 缺失" 误判（项目非 Node）
  - feature/backup-script 状态描述错误
  - 未提交文件列表严重低估（实际 8 modified + 14 untracked）
  - "每月数十次 APNetwork 崩溃" 无证据
  - ~~NightOps 误报~~条目查无出处
  - ~~待补飞书 doc_id~~ 划线混乱（实际是 IM chat）
  - 新增 P0: PROXY DOWN 127.0.0.1:25017
  - 新增 PS 脚本编码 bug 记录
