# Life 日报摘要 · 2026-12-21

### 00:22 增量
- 当日首场，产物未到点属正常时序（08:00 / 10:00 / 00:30 / 00:59）。已建三份 12-21 文件。
- 🟢 429 跨日连续第 38 窗清零（12-20 全天 116 条；12-21 至今 0 条），仍不判为恢复。
- 🟡 IdleTimeout 1 次（M2.7，59.9s，02 分档）。context_overflow 0。
- Gateway uptime 4d02h33m，RSS 3.54 GB，CPU 137%。
- 12-20 结论沿用：总播放 +4.3%，加权点赞 −1.56pp，加权币藏 +0.48pp，加权弹幕 +0.74pp；明确 AI 占比 16.4%（12-19 为 49.5%）；两天 top10 零重合。
- 12-20 已给 12 条选题，本场不追加。

### 00:52 增量
- 上游 Scout 已出（`heartbeat/nightly-scout-2026-12-21.md`，00:37）：arXiv 1221 NEW 0 篇（周末真实零，4 list 页与 1220 逐字节 SAME；周一批次预计 12-21 09:00 上线）；The Decoder +10，OpenAI/Google/Anthropic +0；HN top30 换血 28/30，头部 Anthropic 科学自由威胁 2731、Opus 5.5 拒写生物学代码 1691、Don't pay Claude API rates 912、Block Anthropic traffic 841；LanceDB 944 行 max date 12-19。
- 🟢 429 连续第 39 窗清零（12-21 至今 0 条）。IdleTimeout 1 次（M2.7）。context_overflow 0。
- 🟡 **新根因线索**：00:31:45 gateway main-thread stall 6.47s，同窗 slow SQLite transaction hold 10 次 / slow reclamation 4 次，与 Scout NightOps 连续第 4 天 setup timeout 时间重合。
- 🟡 NAS `/mnt/h` 可用 47 G / 100%（昨日 53 G）。memory-lancedb-pro hook 超时密集（12-20 全天 195 次）。memory-weekly-audit consecutiveErrors=2。
- Gateway uptime 4d03h03m，RSS 3.72 GB，CPU 137%。
- 本场给出 4 条选题（Anthropic 科学自由 2731 / arXiv 真实零证伪 / OpenAI 贷款+数学双线 / Meta Muse 广告化）。

### 01:00 增量（Life NightOps）
- 当日第一方产物仍未到点（新闻摘要 08:00、B站日报 10:00）；Scout 00:37 已产出，本场无新增素材，选题沿用 00:52 的 4 条。
- 🟡 **新根因证据**：00:59:12 main-thread stall 2,189ms，profile 首位 typebox `getValidator` 940.5ms（normalizeMcpToolCatalog）；life 工具目录 276 个（MCP 231）。12-20 全天 156 次 stall 中 27 份 profile 同为该堆栈 → MCP 工具目录 schema 校验嫌疑最大，建议 owner 评估精简/缓存。
- 🟡 今日 slow transaction hold 13 次（00:59:32 一次 5.2s/coder 库）；slow reclamation 5 次；lancedb hook 超时 12 次。
- 🟡 Gateway CPU 137%、RSS 3.58 GB、uptime 4d03h11m；NAS 47G/100%；memory-weekly-audit 仍 err=2。
- 🟢 IdleTimeout 仍 2 次（无新增）、context_overflow 0、MiniMax 429 0 条；17 个 cron ok。

### 01:22 增量
- Life NightOps 00:59 场成功并已投递（`om_x100b7db4d260cca0b0bfb3dddcf191e`），其内容见 01:00 节，不重复。
- 🟢 429 连续第 40 窗清零。IdleTimeout 今日第 3 次（本窗 ~01:02，M2.7）。01:02 后无 main-thread stall，slow SQLite 2 次。context_overflow 0。
- Gateway uptime 4d03h33m，RSS 3.50 GB，CPU 137%。无新选题。

### 01:52 增量
- 无新产物。🟢 429 连续第 41 窗清零。IdleTimeout 今日第 4 次（M2.7）。
- 🟡 slow SQLite 今日 transaction hold 20 次 / reclamation 8 次；本窗最大 6,738ms（cold-maintain，主线程阻塞近 6.7s）→ 与 setup timeout 形态一致，建议挪出主线程或错峰。
- 🟡 main-thread stall 01:25 后 1 次（1,036ms，GC 首位），较 00:31 的 6,468ms 收敛；typebox/MCP schema 校验仍是主因候选。
- Gateway uptime 4d04h03m，RSS 3.61 GB，CPU 137%。无新选题。

### 02:22 增量
- 无新产物。🟢 429 连续第 42 窗清零。IdleTimeout 今日第 5 次（M2.7）。🟢 01:55 后无 stall。
- 🟡 slow SQLite 今日 transaction hold 24 次 / reclamation 11 次（半小时内 +4/+3），底层争用未停。
- Gateway uptime 4d04h33m，RSS 3.72 GB，CPU 137%。无新选题。

### 02:52 增量
- 无新产物。🟢 429 连续第 43 窗清零。🟢 本窗 IdleTimeout 0（今日 5 次）、context_overflow 0、无新 stall。
- 🟡 slow SQLite 今日 transaction hold 26 次 / reclamation 11 次（本窗 2 次：2,257ms、1,408ms）。
- Gateway uptime 4d05h03m，RSS 3.65 GB，CPU 137%。无新选题。

### 03:22 增量
- 无新管线产物；旁路 dreaming/session-corpus 已回补（非 Life 管线）。
- 🟢 429 连续第 44 窗清零。🟢 本窗 IdleTimeout 0（今日 5 次）、context_overflow 0。🟢 stall 1 次仅 567ms。
- 🟡 slow SQLite 今日 transaction hold 28 次 / reclamation 14 次，本窗 2 次 lifecycle-projection-commit 6,073ms / 4,112ms 跑在主线程 → 建议回收任务移出主线程或错峰。
- 🟡 NAS `/mnt/h` 可用 41 G / 100%（03:00 备份后较 47 G 再降）。
- 🟡 NAS 递归 find 挂死 29 分钟（已终止），改用 df 口径。
- Gateway uptime 4d05h33m，RSS 3.50 GB，CPU 137%。无新选题。

### 03:52 增量
- 无新产物。🟢 429 连续第 45 窗清零。🟢 本窗 IdleTimeout 0（今日 5 次）、context_overflow 0、无新 stall。
- 🟡 slow SQLite 今日 transaction hold 30 次 / reclamation 15 次（本窗 +2/+1）。NAS 41 G / 100% 持平。
- Gateway uptime 4d06h03m，RSS 3.47 GB，CPU 137%。无新选题。

### 04:22 增量
- 无新产物。🟡 **429 复发**：03:56:09 起本窗 12 条（M2.7 2 条、M3.1-Flash 2 条，均 fallback deepseek-flash），为连续 45 窗清零后首次复发 → 「仍不稳」，充值/降额建议升级。
- 🟡 main-thread stall 本窗 6 次，最大 **18,506ms**（04:06:21，task=agent.prepare，self 首位 [native]），另 2,287ms typebox。slow SQLite 今日 hold 39 / reclamation 19。
- 🟢 本窗 IdleTimeout 0（今日 5 次）；context_overflow 0。🟡 NAS 可用 36 G / 100%（再降 5 G）。
- Gateway uptime 4d06h33m，RSS 3.52 GB，CPU 137%。无新选题。

### 04:52 增量
- 🔴 **NAS `/mnt/h` 可用 8.7 G / 100%**（04:22 为 36 G，半小时降 27 G），需 owner 立即决定清理/扩容。
- 🟡 429 本窗再 12 条，12-21 累计 24 条（03:56 起连续两窗）。IdleTimeout 本窗 1 次（今日 6 次）。context_overflow 0。
- 🟡 stall 本窗 6 次（最大 2,285ms，较 18,506ms 收敛）；slow SQLite 今日 hold 44 / reclamation 19。
- Gateway uptime 4d07h03m，RSS 3.42 GB，CPU 137%。无新选题。

### 05:22 增量
- 🔴 **NAS `/mnt/h` 可用仅 49 M / 100%**（04:52 为 8.7 G，30 分钟再降 8.6 G），即将写满，08:00 摘要 / 10:00 日报相关写入可能失败 → 请 owner 立即处置。
- 🟡 429 本窗 3 条，12-21 累计 27 条（速率放缓）。IdleTimeout 本窗 1 次（今日 7 次）。context_overflow 0。
- 🟡 stall 本窗 3 次（最大 1,133ms）；slow SQLite 今日 hold 49 / reclamation 21。
- Gateway uptime 4d07h33m，RSS 3.42 GB，CPU 137%。无新选题。
