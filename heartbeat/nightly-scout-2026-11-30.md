# 夜间 Scout 报告 · 2026-11-30（执行于 00:30–02:00 CST）

采集窗口：2026-11-29 → 2026-11-30 ｜ Scopes：AI / Agents / MCP

## 采集与产出总览

| 项 | 值 |
|---|---|
| 原始产物 | 32+ （scout-raw/*1130*：四个 arxivlist 列表页 + 三个 arxiv full XML + gh 18 文件 + dec 页面 + rss/hn） |
| arXiv 抓取口径 | 三路并集（API max_results=300 × 3 组 + 公告列表页 show=250 反查 + id_list 分批补捞 ≤50/批） |
| arXiv 补捞 | 列表页 2746 个 id，API 已覆盖 795 → 缺口 2285 篇 **全部补捞完成**（arxiv-recover-raw-1130.jsonl 唯一 id 2285） |
| arXiv union | 3080 条（api 795 + listing-recovery 2285） |
| arXiv 本窗口新增 | **0 篇** —— 且这次是**真信号**（见下） |
| 图谱 | graphify-out/2026-11-30/：**nodes 169 / links 321**（release 33 / commit 43 / advisory 44 / news 32 / arxiv 0） |

## 「零新增」这次是真的（与 11-28 的假信号性质不同）
- 11-28 判定「零增量 = 正确」**是错的**：当时只用 arXiv API 单次查询（max_results 静默截断），三路并集后同一窗口恢复出 105 → 1914 篇。
- 本场**三路并集全部跑完**（列表页 2746 id、缺口 2285 篇全部补捞、union 3080 条）后，NEW vs all-history = 0、NEW vs 1129-window = 0。
- 原因：arXiv 自 **2026-11-25T18:59:57Z** 之后无新批次发布（周五/周末不发布），本窗口覆盖的 id 全部已在此前窗口出现。
- 判据固化：判定「本期无新增」必须确认 (a) 走的是三路并集 (b) 补捞缺口 = 0 (c) union 与历史完全重合 —— 三者齐了才是真信号。

## 工程改进：prep 脚本改为「可续跑 + 时间预算」（可复用）
- 背景：id_list 补捞 1130 需 31~55 批，**单次 exec 装不下**（110s 封顶即被杀）；而 setsid+nohup 的后台进程**会随 exec 会话结束被回收**（实测：日志 0 字节、进程消失）→ 后台长跑不可靠。
- 改动（仅改我自己的 prep_arxiv_1130.py）：补捞结果**追加**到 arxiv-recover-raw-<S>.jsonl（每批 flush）+ 从该文件与已有 parsed 文件**读取已完成 id** → 断点续跑；新增 PREP_BUDGET_SEC（默认 85s）**预算内优雅退出**。
- 实测：本场靠该机制在 4 轮 exec 内跑完 2285 篇补捞（单轮约 500 篇）。
- 复用：cp prep_arxiv_1130.py prep_arxiv_1131.py && sed -i 's/1130/1131/g'；窗口环比基线需另把 parsed-1129 改为 parsed-1130。
- 另记一次踩坑：`pkill -f prep_arxiv_1130` 把**执行该命令的 shell 自己也杀了**（命令行含同样字符串）→ 改用 `pkill -f 'prep_arxiv_11[3]0'` 之类不自匹配的写法。

## 本机待处理事项（需 ZP 决策）

### RSS 已趋平（撤回我 11-29 的预测）
- 11-29 我称「38MB/h → 8GB 约 40 小时内」→ **未兑现**：11-29 01:48 = 6.57GB → 11-30 00:32 = 6.46GB；watchdog 连续 4 次采样均 6GB/cpu 37% → **平台期**。
- → **RSS 不再是重启的首要理由**（watchdog 按 6GB 阈值告警，属阈值触发而非趋势）。
- 教训：两点差值外推不可靠，应看连续采样是否单调，并区分「平台期 vs 线性上升」。

### P0-1 租约泄漏 53 行（唯一只能靠重启清理的）
- agent_database_leases：8(11-22) → 25 → 32 → 39 → 46 → **53 行**（约 +7/天），全部 owner_pid=36001
- owner 进程存活 ⇒ 永不判 stale ⇒ **只有重启 gateway 才会自动回收**

### P0-2 卡死投递条目（自维持循环）
- id 4c89a409-533d-488f-bd2f-fb159669ae15（session_key=agent:work:main，unknown_after_send，enqueued_at=11-23 04:42:10）
- retries 129 → 311 → 410 → 554 → 697 → 841 → **985**，仍 pending（updated 11-30 00:32）
- **目标就是本飞书群** → 仍有本应送达的消息从未发出
- 受害面：SQLite 错误 11-29 全天 1943；受害方恒为 work；HB-work 持续连败

### P1 建议
1. **重启 gateway**（理由已收敛为租约 + work 库状态，RSS 不再是首要理由）
2. `openclaw doctor --state-sqlite compact` 清掉孤儿投递条目
3. `memory-lancedb-pro` 的 15s auto-recall 超时（11-25 NightOps 与 11-27 digest 的 OPENCLAW_DIRECT_ABORT 同源）
4. 摘要链加韧性：搜索全失败时应保留上一份报告并**明确告警**，而非静默「0 条跳过」（11-26 因此漏发一整天）

## 摘要链状态
- 11-28 ok、11-29 ok（均 08:00→08:04）→ 连续两天正常

---

*由 OpenClaw NightOps 自动生成 · 2026-11-30 02:00*
