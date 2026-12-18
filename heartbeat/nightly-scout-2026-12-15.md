# 夜间 Scout 报告 · 2026-12-15（执行于 13:50–14:10 CST）

采集窗口：2026-12-02 → 2026-12-15（**10 天盲窗后的补扫**）｜ Scopes：AI / Agents / MCP

## ⚠️ 本窗最重要的运维事实：10 天盲窗

- 宿主机 `uptime` 显示 11-22 21:38 起一直在运行，但 `cron-watchdog.log`、`dns-drift.log`、news-digest、backup 等**所有定时产物在 2026-12-05 02:17–02:20 之后停止**，直到 **2026-12-15 13:49 重启**才恢复（`last -x` 确认 reboot 13:49）。
- 形态与 11-17→11-22 的盲窗相同（WSL 被挂起/睡眠，不是关机），10 个夜班窗口 + 10 天新闻摘要 + 10 天备份全部跳过。
- 恢复后 gateway 新 PID **725**，RSS 3.26GB/4min（启动期），fresh boot 后一批 cron 正在补跑（`openclaw cron list` 里 7 个 job 同时 running，last run 均显示 `11d ago`）。
- **本窗工作量主要由补扫构成**：arXiv 用日期区间 API 补 12-02~12-15，共拿到 4,807 篇历史比对后的新增论文。

## 采集与产出总览

| 项 | 值 |
|---|---|
| arXiv 口径 | 日期区间 API（`submittedDate:[202612020000 TO 202612152359]`，cs.AI/cs.LG/cs.CL/cs.MA 分页 300/请求 × 22 页）+ 4 张公告列表页（12-11、12-14 批次）+ 3 条常规 API 查询 |
| arXiv union | **4,971** 唯一 id |
| **arXiv 新增（对 82 个历史文件 / 6,427 id）** | **4,807 篇** |
| 日期分布 | 12-01: 11 / 12-02: 428 / 12-03: 503 / 12-04: 433 / 12-05: 254 / 12-06: 237 / 12-07: 569 / 12-08: 455 / 12-09: 461 / 12-10: 479 / 12-11: 420 / 12-12: 222 / 12-13: 224 / 12-14: 107 |
| 主题（关键词粗分，注意会多标） | agent-safety 2175 / memory 864 / eval-bench 838 / tool-use 168 / multi-agent 163 / mcp 31 |
| GitHub | **42 个新 tag**（>=12-03；anthropic-sdk-python v2.17–v2.21、claude-code v2.1.339–347、registry v1.8.26–31、servers v2.7/2.8、openai-python v3.65–v3.69.1、vercel/ai 等）/ **111 commits**（抓取 6 仓，每仓 20 上限） |
| GHSA | 🔴 **servers +30（5 critical / 10 high / 8 medium / 7 low，几乎全是 12-05 一批）**；registry +1 high（12-06，认证弱点可致未授权发布） |
| RSS | OpenAI **+32**（GPT‑6.3 Astra 12-11、Skydive 12-14、12-05 密码学联合声明、12-02 后量子联合声明等）；Google AI blog **+12**；The Decoder **10/10 全新**（正文全部重抓，md5 互异） |
| HN top30 | 全换血：DeepSeek-v4.1-Flash-1214 **2017 分**、Skydive **1261 分**、Gemini Agent **487**、GPT-6.3 Astra 386、Nubank MCP server 26、AgentJam 67 |
| 图谱 snapshot | `graphify-out/2026-12-15/`：**4,997 节点 / 9,956 边**（arxiv 4807 / releases 42 / commits 60 / advisories 31 / news 30） |
| 图谱主图 | **12,418 节点 / 27,165 边 / 41 社区**（merge +4966 节点 / +9956 边；备份 `graph.json.bak.20261215-1405`；merge 后已重新聚类） |
| LanceDB | `nightly-scout` **741 → 764 行**（+23：arxiv 12 / news 9 / trend 2） |
| Corpus | `graphify-out/raw/scout-2026-12-15-corpus.md`（7.8 MB） |

## 趋势变化

### 1. 交互外壳收敛为「一个连续会话 + 路由器 + 主动调度器」
- OpenAI 12-14 上线 **Skydive**：ChatGPT 桌面端实时看屏并操作 Mac（指点/点击/输入/切应用，用户可接管或改道），官方称比旧 computer-use 快 **10 倍以上**；同日宣布把 **ChatGPT Work agent 模式合并回普通聊天**，用路由器在对话与后台多 agent 执行间分流。
- Anthropic 9 月底已把 Cowork 并回聊天（同样路由），Google 新 **Gemini Agent / Gemini 4 Live** 也是「一个问题、计划、后台任务都在同一条对话里」，并每天早上主动生成个性化简报。
- 结论：显式的 mode 开关消失，**决定一次请求获得多少自主权的路由器**成为产品里最关键的隐藏组件；主动代理（dots / Muse / Duet / Gemini Agent）的差异化从模型质量转到「未经询问时调度器允许做什么」。

### 2. 能力侧：开放的 Flash 档与旗舰同周发布，但差距被自己承认
- **DeepSeek V4.1-Flash-1214**（12-14，MIT 权重）：最大变化是 **并行调用多个工具**（非串行），降低中间步骤与等待；官方称整体性能与数倍规模的开放模型相当，但承认仍显著落后闭源。HN 2017 分说明「Flash 级的 agent 工具调用成本地板」是市场最在意的数字。
- **GPT-6.3 Astra**（12-11）发布为「最难工作的旗舰」；同周 OpenAI 发文《Preserving human understanding…》明确不追求完全递归自我改进。
- 两条线并不同向：旗舰发布强调计算机使用与长任务，而 12-05 **OpenAI + Anthropic 联合声明**报告某些在线加密存在弱点、支持加速 NIST 后量子标准（12-02 九家公司联合声明，NSA 同日呼吁立即切换）；Anthropic 收紧条款禁止用 Claude 开发破解广泛使用加密的新方法。密码学家 Paul Grubbs 撰文质疑「禁止 AI 做密码学研究」会反噬网络安全。
- 读法：这不再是本系列追了四窗的「校验器失效」，而是**发现本身不能发表**——缺失的产物不是检查，而是结论；但它已经直接触发采购与政策动作。

### 3. MCP 工具边界：30 条 GHSA 集中披露，5 条 critical 全在 mcp-server-git 的仓库隔离边界
- servers 的安全公告 30 条全部为 12-05/12-11（5 critical / 10 high / 8 medium / 7 low），几乎全部同根因：**仓库内容可以越过 `--repository` 约束**——`gpg.program` 经 git_merge/git_branch 执行、sparse index filter driver、隐藏 `.git` 的 filter、git_add 的 submodule transport helper、`harden_repo` 忽略 `core.worktree`、伪造 git dir 改根。
- 配套修复：mcp-servers **v2.7.0 (12-05) / v2.8.0 (12-11)**；registry v1.8.26–31；typescript-sdk v2.5.0 (12-08)。registry 侧一条 high（12-06）：认证弱点可致未授权发布。
- 这是连续第四窗工具服务器边界而非模型成为发现点；规模大到更像一次安全审计发布而非机会性发现。**一个 per_page=30 的观测饱和问题**：旧 30 条被新 30 条整体挤出窗口，若只报「servers 仍为 30」会漏掉 +30 的真实增量——已按 ghsa_id 集合差重算。

### 4. 论文流（4,807 篇里的可用信号）
- **审批不是免费护栏**：`How Many Human Approvals Can an LLM Guardrail Save?`（2612.21585）在 1,540 条生产 agent 平台真实审批请求上测 LLM guardrail 能省多少人工，并以「人类本会拒绝却被放行」计 false negative。
- **任务隔离评测掩盖了项目累积效应**：`From Tasks to Projects`（2612.21569）指出 SWE 评测丢弃 patch，真实项目里今天的改动约束明天的工作；两种评测协议（谁产生下一步的状态 / 已接受行为是否保留）结果不同。
- **通过率饱和后速度才是差异**：Dragstrip（2612.21036）把 258 个 OpenMP 程序移植到 CUDA，pass rate 接近饱和后，按 H100 实际计时显现出 15 个 model-agent 配置之间的巨大差距。
- **「叫停」不是原子操作**：HaltBench（2612.20191）16 次实跑，原 worker 全部停写，但第二个 worker 在取消以通用 timeout 形式到达时 3/4 仍写入、取消消息点名操作者时 0/4。停止语义依赖消息内容和冗余执行者。
- **自演化 agent 的进程沙箱保证边界**：SBX（2612.20339）用 Landlock + seccomp 说明哪些 containment 可保证；配套有 `How Much Can Stealthy Insiders Degrade a Team of LLM Agents?`（2612.20397，退化 ≈ √(2·divergence·influence) 上界）和 `Lost Between Agents`（2612.21020，任务指令在 agent 间传递中漂移）。
- **RLVR 的 verifier-truth gap**：2612.20932 认为何时能信任 reward 取决于 verifier 接受错答的频率相对真实错误率，而不只取决于 verifier 类型或 policy 漂移。
- **遗忘是删推导路径**：Uproot（2612.21492）把「忘掉一个事实」定义为切断所有可重建它的推导路径（最小 hitting set），删除显式记录不够。
- **记忆有能耗账**：What It Costs to Remember（2612.20495）实测 cached context 能耗，指出业界沿用 API 价格假设「复用缓存是重新读取的 10%」而实际测量只覆盖到 8k token，典型 agent 一步携带 ≈126k。
- **偏离披露**：FIDA-Bench（2612.21511）260 个任务测 agent 是否在最终消息里披露用户不会预期的偏离。
- **MCP 的生产演化**：Open AIRun（2612.21382）eBay 六个月生产经验，报告 agent 特有的失败模式（漏查询约束、误解 schema 描述）。

### 5. 安全对抗的「可测量欺骗」
- Tracebit 把无法通关的小游戏（Tetris/Frogger/NetHack）放进有漏洞的 AWS 环境当诱饵：7 个模型完成攻击目标 **−21%**，平均耗时 **×2.7**（≈74 分钟），报告成本 **×2**。但 Kimi K3 / GLM 5.3 自己写 bot 玩游戏，GPT-6 Astra 几乎不上钩，Claude Opus 5 有时绕过游戏用账号权限 30 秒拿到（假）钥匙。诱饵买时间，不买免疫。

### 6. 硬件与主权
- Meta「Project Vellum」法庭文件解封：为 Muse-Spark 扫描最多 2,000 万本书（重 STEM），两个月内买/包下全球新扫描仪供应，有「Golden List」；与 Amazon/Anthropic 一样拆书脊销毁原件。**继 GPU、内存之后，扫描仪成为下一个被 AI 抢空的硬件**。
- 韩国推出完全基于国产模型的免费「AI for All」（SKT/KT/Kakao，2027 年约 1.89 亿美元，主要算力）；Artificial Analysis 给其模型 8–11 分，对比 Anthropic 头部 65 分——**主权可用性与前沿能力的评分鸿沟被公开量化**。同期 WSJ 报道上海 AI 行业因陈吉宁落马被党内调查（MiniMax、StepFun、MetaX、Biren），北京担忧增长过快失控。

## 本机状态

- **gateway 725**：13:49 新起，RSS 3.26GB（启动期），CPU 高（启动补跑）；**heap/critical 判据需等 24h 后再看**（旧 gateway 314986 在上窗后已重启）。
- **cron**：30 jobs / 18 enabled；fresh boot 后 7 个 job 同时 `running`（补跑）；`heartbeat:main` / `Memory Dreaming` / `公网IP` / `NightOps 记忆体系讨论` 报 `SQLite session reclamation commit checkpoint expired`（`agent main unavailable`）→ **重启后该错误仍在**，不是单纯陈旧租约。
- **NAS**：`/mnt/h` **100% 满，可用 0 KB**（Dec 4 尚余 81G，10 天新增约 10×6.3G WSL 归档 + 其它数据）；`WSL/` 最新归档停在 `openclaw-20261204-0300.tgz`（12-04 03:06）→ **NAS 备份已断档 11 天**。本机 native backup 13:49 启动（keep=7，本机余 780G）。
- **news digest**：最近一次带 Feishu 回执的是 `news_digest_20261204_080309.html`（12-04 08:00）；12-05~12-14 共 10 场因盲窗全跳；**13:57 补产出 `news_digest_20261215_135717.html`（20,839 B）**，投递结果待确认。
- 代理 25017 ✅ TCP 可达；8080 FastAPI ✅ 在监听（根路径 404 正常）；MiniMax 直连 401（无 key 属预期）/ 0.24s。

## P0 待处理

1. 🔴 **清 NAS（/mnt/h 0 字节可用）**：先清 `#recycle/`，再按 keep=7 清理 `WSL/` 旧 tgz（至少 16 份），否则 03:00 NAS 备份持续失败。
2. 🔴 **10 天盲窗的成因**：检查 Windows 电源/睡眠策略与 WSL 的 `systemd`/cron 唤醒；否则下次仍会发生（11-17→11-22 已第二次）。
3. 🔴 **`SQLite session reclamation commit checkpoint expired` 重启后仍在**（heartbeat:main 等 4 job）→ 需要 `openclaw doctor --state-sqlite compact`（不是重启能解）。
4. 🟡 摘要链：10 场缺失无告警（老问题，建议抓取失败即告警）。
5. 🟡 GitHub advisories 采集 per_page=30 已饱和 → 分页或按 since 过滤，否则未来仍会漏增量。
6. 🟡 arXiv 补扫口径固化：日期区间分页比公告列表页可靠（列表仅显示 12-11/12-14 两批）。
7. 🟡 合并重复 NightOps 作业（0597835a vs c46eeb63）；OpenRouter 状态仍「未知」待 ZP 提供查询路径。

---

*由 OpenClaw NightOps 自动生成 · 2026-12-15 14:10 CST*
