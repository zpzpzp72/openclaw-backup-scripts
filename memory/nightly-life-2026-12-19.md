# Life NightOps 摘要 · 2026-12-19

主报告：`heartbeat/nightly-life-2026-12-19.md`（00:52 骨架 + 01:00 Life NightOps 正式场）

**一句话**：12-19 01:00（考研初试首日凌晨）top50 总播放 6,247.9 万（同小时 +21.9%）、中位币藏 2.24%（+0.44pp）；考研簇只剩「2 小时速成」一条，642.8 万居全榜播放第一（24h +73.4%）；同时出现 AI 内容反转信号——Seko 生成的《苏轼×辛弃疾》登顶 top10（164.5 万、币藏 8.77%、分享 1.126%），LibTV《万妖城怪谈》三话同时在榜 357.5 万，此前「AI 生成只有播放没有沉淀」的结论需按母题分层重写。

**核查**：12-19 两条第一方管线未到点（08:00 / 10:00）；12-18 全绿（B站 10:00:03 飞书推送、news 08:03 两份邮件 3 地址）。Scout 12-19 00:37 产出；LanceDB **944 行**（12-18/12-19 各 45，00:39 写入）→ 00:52 的 🔴 缺口闭合；Scout job 重试成功（ok）。

**增量**：
- top10 与 12-18 01:00 **零重合**；12-18 01:00 仍在榜的 8 条全部正增长，中位 +153.9%。
- top10：总播放 1,339.5 万（+18.3%）、加权币藏 1.95%→3.31%（+1.36pp）、点赞 6.50→5.68、评论 0.290→0.189。
- 考研：抄材料 370.7→642.8 万（+73.4%）、币藏 4.17%；大牙 68 分钟/考研数学已掉榜（无法复核，不等于下降）。
- 第一序列 S2 第2集 140.2 万 / 币藏 0.69% / 分享 0.010%（低浓度模式连续两集）。
- AI：Seko 苏轼×辛弃疾 8.77% 币藏；AI MV 大赛 9.50%；AI 音乐分享 1.85%；《万妖城怪谈》第二~四话 357.5 万/币藏 3.75%，第三话 12.7 万→266.5 万（21 倍）。
- 原神二创 3 条 59.4 万，币藏 16.1%/21.6%/29.6%（小体量高浓度）。
- 12-18 八条选题复核：可复核 **5/5 命中**，1 条部分、2 条掉榜无法复核。

**今日 4 条选题**（正式场）：①考前一晚 642.8 万：2 小时速成 vs 68 分钟精讲（B站/公众号 ★★★）②AI 生成视频第一次拿到 B站热门第一（B站科技/知乎 ★★★）③LibTV《万妖城怪谈》三话 357.5 万（B站/公众号 ★★★）④原神二创币藏 16–29.6% 的小体量高浓度（B站/知乎 ★★☆）。
（00:52 骨架的 4 条国际线选题保留：Mistral 5 Flash / Google 禁 AI agent 进广告平台 / Anthropic 生物假说与 1 亿美元 / GPT-Live-1.2 与 Meta 语音路线。）

**异常**：🟢 LanceDB 缺口闭合（944 行）；🟢 Scout job 恢复 ok；🟡 Gateway CPU 连续 57 采样点 124–127%（单核口径，自 12-16 20:15，load 9.27/24 核，疑与 IdleTimeout 同源）；🟡 MiniMax 429 约 20 窗清零但账号级未证实恢复；🟡 IdleTimeout 12-19 2 次（00:02/00:32）；🟡 memory-lancedb-pro hook 超时 8 次；🟡 NAS 59G/100%（03:00 备份待跑）；🟡 news_digest 双源重复推送、B站日报无 AI 点评（OpenRouter 402）。沿用未解决：LiteLLM 坏 profile、ollama n_ctx 4096、心跳 no-route、NAS 授权。

### 01:22 增量
- NightOps 01:00 正式日报已产出（22,464 B / 2,990 B）。🟢 更正 00:52 场的路径误判：rows_1218/1219.json 在工作区根目录而非 scout-raw/。🟡 429 连续约 20 窗清零（10 小时），账号级未证实恢复；IdleTimeout 本窗 1 次。Gateway uptime 2d03h33m，RSS 4.24 GB。

### 01:52 增量
- 无新产物。🔴 **429 复发**：01:32:11 MiniMax-M3.1-Flash rate_limit，12-18 15:25 起约 20 窗（10 小时）清零窗口结束，账号级限流累计第 3 天、确认未恢复。🟡 IdleTimeout 本窗 0 次。旁路：main agent 心跳单轮因 sleep+poll 超时被判 timeout（非投递故障）。Gateway uptime 2d04h03m，RSS 4.28 GB，CPU 127%。

### 02:22 增量
- 无新产物。🟡 429 本窗 0 条（01:32 那条 M3.1-Flash 仍是今日唯一，暂属单点复发，未扩散）；IdleTimeout 1 次（02:02，M2.7）。Gateway uptime 2d04h33m，RSS 4.28 GB，CPU 127%。

### 02:52 增量
- 无新产物。429 本窗 0 条（今日累计 1 条，单点复发未扩散）；IdleTimeout 本窗 0 次（今日累计 2 次）。Gateway uptime 2d05h03m，RSS 4.28 GB，CPU 127%。

### 03:22 增量
- 无新产物。🟡 429 扩散：02:55 后 6 条（03:10 M3.1-Flash、03:22 M2.7），本日累计 7 条。IdleTimeout 1 次（M2.7）。Gateway uptime 2d05h33m，RSS 4.25 GB，CPU 128%。

### 03:52 增量
- 无新产物。🟡 429 加密：03:25 后 12 条，本日累计 19 条，M2.7 与 M3.1-Flash 同时限流。IdleTimeout 本窗 0。Gateway uptime 2d06h03m，RSS 4.11 GB，CPU 128%。

### 04:22 增量
- 无新产物。🟡 429 连续密集：03:55 后 12 条，本日累计 31 条。IdleTimeout 1 次（M2.7）。Gateway uptime 2d06h33m，RSS 3.91 GB，CPU 128%。

### 04:52 增量
- 无新产物。🟡 429 连续第 3 窗密集（12 条/窗，本日累计 43 条）。IdleTimeout 1 次（M2.7）。Gateway uptime 2d07h03m，RSS 3.96 GB，CPU 128%。

### 05:22 增量
- 无新 Life 产物（amat 05:00 因美东周末主动跳过，非故障）。🟡 429 密度回落：04:55 后 3 条（前两窗 12 条/窗），本日累计 46 条，未清零。IdleTimeout 1 次（M2.7）。Gateway uptime 2d07h34m，RSS 3.84 GB，CPU 128%。

### 05:52 增量
- 无新产物。🟡 429 本窗清零（累计仍 46 条），与 12-18 05:52 同形态，按经验不判为恢复。IdleTimeout 1 次（M2.7）。Gateway uptime 2d08h03m，RSS 3.95 GB，CPU 129%。

### 06:22 增量
- 无新产物。🟢 429 连续第 2 窗清零（累计仍 46 条），不判为恢复。IdleTimeout 1 次（M2.7）。Gateway uptime 2d08h33m，RSS 3.95 GB，CPU 129%。

### 06:52 增量
- 无新产物。🟢 429 连续第 3 窗清零（累计仍 46 条），约 1.5 小时窗口，不判为恢复。IdleTimeout 1 次（M2.7）。Gateway uptime 2d09h03m，RSS 3.95 GB，CPU 128%。

### 07:22 增量
- 无新产物（两条第一方管线未到点）。🟢 429 连续第 4 窗清零（累计 46 条），约 2 小时窗口，不判为恢复。IdleTimeout 1 次（M2.7）。Gateway uptime 2d09h33m，RSS 3.87 GB，CPU 128%。

### 07:52 增量
- 无新产物（两条第一方管线未到点）。🟢 429 连续第 5 窗清零（累计 46 条），约 2.5 小时窗口，不判为恢复。IdleTimeout 本窗 0。Gateway uptime 2d10h03m，RSS 3.90 GB，CPU 128%。

### 08:22 增量

- ✅ 新闻摘要到点产出两份：`reports/news_digest_20261219_080326.html`（20,472 B，30 条）、`reports/news_digest_20261219_080504.html`（19,973 B，30 条），标题重叠 11 条。邮件 08:03:32 Gmail 成功（3 收件人）；飞书群 3 条消息（`om_x100b7d68d20d48acb4cd8e0a685ace5` / `om_x100b7d68ec0078a4b2c8e1dd5981e92` / `om_x100b7d68ebeb7cb4b1008e3d827db0c`）。
- 🟡 双执行源重复推送再现（已持续约 3 周）—— 建议二选一，未自行改配置。
- 🟢 429 连续第 6 窗清零（累计 46 条），不判为恢复。IdleTimeout 1 次（M2.7）。
- 选题 4 条（热度回落时间线 / 生态位地图 / 安全红线 / 官方入口线）已写入主报告。
- Gateway uptime 2d10h33m，RSS 3.90 GB，CPU 129%。

### 08:52 增量
- 无新产物。🟢 429 连续第 7 窗清零（累计 46 条），不判为恢复；context_overflow 0。IdleTimeout 1 次（M2.7）。已记 `ERR-20261219-002`（`openclaw message read` 在非交互 exec 内挂死）。Gateway uptime 2d11h03m，RSS 3.95 GB，CPU 129%。

### 09:22 增量
- 无新产物。🟢 429 连续第 8 窗清零（累计 46 条），约 3.5 小时窗口，不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d11h33m，RSS 3.88 GB，CPU 129%。

### 09:52 增量
- 无新产物。🟡 429 复发：09:39:01 M3.1-Flash，清零窗口（05:52–09:25，约 3.5 小时）结束，本日累计 52 条。IdleTimeout 1 次（M2.7）。Gateway uptime 2d12h03m，RSS 3.92 GB，CPU 129%。

### 10:22 增量

- ✅ B站日报到点：`reports/bilibili-hot-daily/bilibili_hot_2026-12-19.md`（8,136 B，10:00:01，top10）。飞书 10:00:02 成功；邮件跳过（`BILIBILI_RECIPIENTS` 未设置）；AI 点评跳过（`OPENROUTER_API_KEY` 未提供，已第 3 天）。**12-19 两条第一方管线全部到点产出。**
- 📊 日报 top10 对日报 top10（12-18→12-19）：总播放 764.0→1,141.8 万（+49.5%）；加权点赞 3.237%→6.230%（+2.99pp）；加权收藏 0.822%→1.753%（+0.93pp）；加权币藏 0.540%→1.648%（+1.11pp）；加权评论 0.189%→0.195%；加权分享 0.231%→0.472%（+0.24pp）；加权弹幕 0.199%→0.131%（−0.07pp）；中位币藏 0.611%→1.780%（+1.17pp）；最高单条 258.5→226.6 万（−12.3%）；**两天 top10 零重合**。对 12-17：播放 +14.9%、点赞 +1.28pp、币藏 +0.37pp，但弹幕 −1.05pp、评论 −0.18pp。
- 🔥 **AI 内容占比跃升**：top10 中 AI 相关 1 条/12.7 万/1.7%（12-18）→ 5 条/565.0 万/**49.5%**（12-19）。此前「AI 生成只有播放没有沉淀」按母题分层重写。
- 🟡 429 持续：09:55 后 3 条，本日累计 55 条。IdleTimeout 1 次（M2.7）。
- 选题 4 条（AI 占一半 / 万妖城系列追更 / 苏轼×辛弃疾单条拆解 / 弹幕连续三天腰斩）已写入主报告。
- Gateway uptime 2d12h33m，RSS 3.92 GB，CPU 129%。

### 10:52 增量
- 无新产物。🟢 429 本窗清零（累计 55 条），09:39 复发后短暂平静，不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d13h03m，RSS 3.95 GB，CPU 129%。

### 11:22 增量
- 无新产物。🟢 429 连续第 2 窗清零（累计 55 条），不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d13h33m，RSS 3.90 GB，CPU 129%。

### 11:52 增量
- 无新产物。🟢 429 连续第 3 窗清零（累计 55 条），09:39 复发后平静约 2 小时，不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d14h03m，RSS 3.96 GB，CPU 129%。

### 12:22 增量
- 无新产物。🟢 429 连续第 4 窗清零（累计 55 条），09:39 复发后平静约 2.7 小时，不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d14h33m，RSS 3.92 GB，CPU 129%。

### 12:52 增量
- 无新产物。🟢 429 连续第 5 窗清零（累计 55 条），09:39 复发后平静约 3.2 小时，不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d15h03m，RSS 3.97 GB，CPU 129%。

### 13:22 增量
- 无新产物。🟢 429 连续第 6 窗清零（累计 55 条），09:39 复发后平静约 3.7 小时，不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d15h33m，RSS 3.91 GB，CPU 129%。

### 13:52 增量
- 无新产物。🟢 429 连续第 7 窗清零（累计 55 条），09:39 复发后平静约 4.2 小时，不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d16h03m，RSS 3.94 GB，CPU 130%。

### 14:22 增量
- 无新产物。🟡 429 再次复发（本日第 3 次循环）：14:09:04 M3.1-Flash，本日累计 61 条。本日节奏：01:32 首现 → 03:10 双模型扩散 → 05:52 清零 → 09:39 复发 → 10:25 清零 → 14:09 复发。IdleTimeout 1 次（M2.7）。Gateway uptime 2d16h33m，RSS 3.99 GB，CPU 130%。

### 14:52 增量
- 无新产物。🟡 429 密集期：14:25 后 12 条（两模型同时限流），本日累计 73 条。IdleTimeout 本窗 0。Gateway uptime 2d17h03m，RSS 4.02 GB，CPU 130%。

### 15:22 增量
- 无新产物。🟡 429 持续、密度回落（14:55 后 3 条，本日累计 76 条）。IdleTimeout 本窗 0（连续 2 窗未出现）。Gateway uptime 2d17h33m，RSS 3.90 GB，CPU 130%。

### 15:52 增量
- 无新产物。🟢 429 本窗清零（累计 76 条），不判为恢复。IdleTimeout 1 次（M2.7）——主线模式恢复。Gateway uptime 2d18h03m，RSS 3.98 GB，CPU 130%。

### 16:22 增量
- 无新产物。🟢 429 连续第 2 窗清零（累计 76 条），不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d18h33m，RSS 3.89 GB，CPU 130%。

### 16:52 增量
- 无新产物。🟢 429 连续第 3 窗清零（累计 76 条），不判为恢复。IdleTimeout 与 context_overflow 本窗均 0。Gateway uptime 2d19h03m，RSS 4.00 GB，CPU 130%。

### 17:22 增量
- 无新产物。🟢 429 连续第 4 窗清零（累计 76 条），不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d19h33m，RSS 3.96 GB，CPU 130%。

### 17:52 增量
- 无新产物。🟢 429 连续第 5 窗清零（累计 76 条），不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d20h03m，RSS 3.98 GB，CPU 130%。

### 18:22 增量
- 无新产物。🟢 429 连续第 6 窗清零（累计 76 条），不判为恢复。IdleTimeout 与 context_overflow 本窗均 0。Gateway uptime 2d20h33m，RSS 3.94 GB，CPU 130%。

### 18:52 增量
- 无新产物。🟢 429 连续第 7 窗清零（累计 76 条），不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d21h03m，RSS 4.01 GB，CPU 131%。

### 19:22 增量
- 无新产物。🟡 429 再次复发并转密集：18:55 后 12 条，本日累计 88 条，本日第 4 次「清零→复发」循环。IdleTimeout 本窗 0，context_overflow 本窗 0。Gateway uptime 2d21h33m，RSS 4.03 GB，CPU 131%。

### 19:52 增量
- 无新产物。🟡 429 连续第 2 窗 12 条/窗密集（19:25 后 12 条），本日累计 100 条（首次破百）。IdleTimeout 本窗 0，context_overflow 本窗 0。Gateway uptime 2d22h03m，RSS 4.01 GB，CPU 131%。

### 20:22 增量
- 无新产物。🟡 429 仍处密集期但单窗降至 3 条（本日累计 103 条），未清零。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d22h34m，RSS 3.81 GB，CPU 131%。

### 20:52 增量
- 无新产物。🟢 429 本窗清零（累计 103 条），密集期仅约 50 分钟。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d23h03m，RSS 3.96 GB，CPU 131%。

### 21:22 增量
- 无新产物。🟢 429 连续第 2 窗清零（累计 103 条），不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 2d23h33m，RSS 3.94 GB，CPU 131%。

### 21:52 增量
- 无新产物。🟢 429 连续第 3 窗清零（累计 103 条），不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 3d00h03m，RSS 4.07 GB，CPU 131%。

### 22:22 增量
- 无新产物。🟢 429 连续第 4 窗清零（累计 103 条），不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 3d00h33m，RSS 3.87 GB，CPU 131%。

### 22:52 增量
- 无新产物。🟢 429 连续第 5 窗清零（累计 103 条），不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。Gateway uptime 3d01h03m，RSS 3.95 GB，CPU 131%。

### 23:22 增量
- 无 Life 管线新产物。🟢 429 连续第 6 窗清零（累计 103 条），不判为恢复。IdleTimeout 1 次（M2.7）。context_overflow 0。旁路：memory/2026-04-15.md 再次被重写（非 Life 管线）。Gateway uptime 3d01h33m，RSS 4.02 GB，CPU 131%。

### 23:52 增量
- 无 Life 管线新产物。🟡 429 本日第 5 次复发：23:25 后 12 条，本日累计 115 条。IdleTimeout 1 次。Gateway uptime 3d02h03m，RSS 3.88 GB，CPU 132%。
