# 夜间 Life 报告 · 2026-12-19

> 本文件由 heartbeat-life（00:52 场）先建骨架；Life NightOps（00:59）若成功产出正式日报，将覆盖或追加本页。后续心跳场只写增量。

## 00:52 心跳场

### Step 1 · 当天产物
- `reports/bilibili-hot-daily/bilibili_hot_2026-12-19.md`：尚未到点（B站日报 10:00 触发）→ 不记异常。
- `reports/news_digest_*.html`（12-19）：尚未到点（08:00 双触发源）→ 不记异常。
- 上游素材：`heartbeat/nightly-scout-2026-12-19.md`（00:37，6,049 B）**已到位**。

### Step 2 · 增量复盘（有数据支撑的部分）
- arXiv 1219 窗口：`collect_arxiv_window.sh 1219` → COLLECT_OK；`verify_arxiv_coverage.py 1219` PASS（可见公告日 missing=0，pool 13,555）。本批 NEW **593 篇**（cs.AI 327 / cs.LG 296 / cs.CL 143 / cs.MA 18，含跨类重复）；published 分布 12-17 = 436 / 12-16 = 75 / 更早 = 82。按「公告日 = published + 1」口径，本批正落 12-18 公告，未误算。
  - 与 12-18 场记录的对比：12-17 批次曾漏采 612 篇并回补 585 篇；本次 1219 窗口**未复现该漏采**，说明 `submittedDate` vs 公告日语义错位在 1219 窗口已按新口径执行。
- RSS 增量：The Decoder +10、OpenAI +1、Google AI Blog +2、Anthropic +1；HN top30 头部 1912 分（Own Your Phone）、1560 分（Mistral 5 Nano and Flash）。
- LanceDB `nightly-scout`：**854 行**（较 764 行补 +90 = 12-16 / 12-17 各 45），最新 date=2026-12-17。
- MiniMax 额度：429 连续 19 窗清零（自 12-18 15:25 起约 9.5 小时）。账号级限流累计 2 天，**未证实恢复，也未再恶化**。
- `LlmIdleTimeoutError`：12-18 全天 Scout 侧统计 35 次（较 12-17 的 182 次明显回落，但未归零）；12-19 00:02:17 与 00:32:16 各 1 次（M2.7，~59.9s，orchestrator main）。Life 侧与 Scout 侧计数口径不同（不同日志源），不混算。

### Step 3 · 选题建议
1. **《Mistral 5 Flash 拿下 Intelligence Index 40 分：非中美之外的最高分开源模型意味着什么》**
   - 平台：B站科技区 / 知乎
   - 角度：不是讲"Mistral 又发模型"，而是把"开源第一梯队正在法国"这件事和 12-18 日报里的国产模型叙事（字节 ArkClaw 9.9 元、小红书 Seal）放在一起算账 —— 谁在承担训练成本、谁在吃推理利润。
   - 素材来源：`heartbeat/nightly-scout-2026-12-19.md`（The Decoder 12-18 19:49 条目）、HN top30「Mistral 5 Nano and Flash」1560 分。
   - 预估热度：高（开源模型 + 榜单第一，两个天然争议点）。
2. **《Google 2027 年起禁止 AI Agent 访问广告平台：这刀砍的是谁的口袋》**
   - 平台：X / 即刻 / 公众号
   - 角度：广告主自动化投放是 AI agent 最快变现的场景之一，Google 直接封禁，等于承认"agent 自主决策流量"这条线在商业化上不可接受。可延伸到 Perplexity 做模型无关 agent 的对比。
   - 素材来源：`heartbeat/nightly-scout-2026-12-19.md`（The Decoder 12-18 16:55 条目；同窗 18:39「Perplexity wades into the AI coding wars with model-agnostic agents」）。
   - 预估热度：中高（平台规则变更 + 行业冲突，但需解释 context）。
3. **《Anthropic 一口气发数百条 AI 生成的生物学假说，同时开 1 亿美元资助：这是科研加速还是数据投毒》**
   - 平台：B站科技区 / 知乎
   - 角度：Claude Conjectures 开放科学假设目录 + 最高 1 亿美元 grants，配合同窗"Anthropic publishes hundreds of AI-generated biology hypotheses"，谈 AI 生成假设的可验证性与资助机制设计的矛盾。
   - 素材来源：`heartbeat/nightly-scout-2026-12-19.md`（Anthropic 12-17 条目；The Decoder 12-18 02:39 条目）。
   - 预估热度：中高（"AI 做科研"话题热度高，且 1 亿美元这个数字自带钩子）。
4. **《GPT-Live-1.2 全双工视频 + Meta 新语音模型：语音交互这一轮谁在做重活谁在陪跑》**
   - 平台：B站科技区
   - 角度：OpenAI 走全双工视频，Meta 是"语音模型持续说话、文本模型做重活"的分工路线 —— 两条不同架构路线正面撞在一起，比单看发布内容更有信息量。
   - 素材来源：`heartbeat/nightly-scout-2026-12-19.md`（OpenAI RSS 12-18 16:00「Introducing GPT-Live-1.2 with full-duplex video」；The Decoder 12-18 19:05 Meta 条目；HN「GPT-Live-1.2 with full-duplex video」79 分）。
   - 预估热度：中（偏技术，需要拆架构才讲得清）。

### Step 4 · 落盘
- 本文件 `heartbeat/nightly-life-2026-12-19.md`（骨架 + 首场增量）。
- `agents/life/memory/2026-12-19.md`（cron 自身状态快照）。
- `memory/nightly-life-2026-12-19.md`：**待 Life NightOps 00:59 产出**（本场不写，避免与 NightOps 冲突）。

### Step 5 · 异常清单
- 🔴 **LanceDB `nightly-scout` 策展行缺口重新扩大**：12-16 / 12-17 已补（+90 行，854 行，最新 date=2026-12-17），但 **12-18 / 12-19 策展 rows 仍缺**（`rows_1218.json` / `rows_1219.json` 不存在），缺口从"连续 3 天停在 764 行"变为"12-17 之后断档"。已持续 2 天。**建议（需 owner/Scout 确认）**：在策展产出环节补 12-18/12-19 的 rows 文件，或确认 rows 生成被 setup timeout 连带打断。
- 🔴 **Scout NightOps 本场 cron status=error**（00:30 首跑 setup timeout，正在重试）—— 报告本身已产出（6,049 B，00:37），但作业报错。已持续 1 天（今日第 1 次）。**建议**：确认重试是否成功；若连续多日 setup timeout，考虑给该 job 放宽 timeout 或拆分 setup/run 两段。
- 🟡 **NAS `/mnt/h` 可用降至 59 G / 100%**（主目录 10 份 tgz 共 58.4 GB，回收站无 tgz），12-19 03:00 备份待跑 → 跑完余量将更紧。已持续 1 天（12-18 观测值为 65 G）。**建议（需 owner 授权）**：确认 03:00 备份产出后是否需要清理旧 tgz；`#recycle` 当前为空，清理不可逆，需授权。
- 🟡 **MiniMax 429 未彻底恢复**：12-18 15:25 起连续 19 窗清零（9.5 小时），但账号级限流已累计 2 天，期间 11:33 复发并扩散到 M3.1-Flash。**建议（需 owner）**：充值或降额；在此之前保留 deepseek-flash 作为 fallback。
- 🟡 **`LlmIdleTimeoutError` 固定超时模式持续**：12-19 00:02:17 / 00:32:16 各 1 次（M2.7，~59.9s，orchestrator main）；12-18 全天 35 次。**建议（需 owner）**：核对该会话是否有长上下文卡在 60s 空闲阈值上的调用，可考虑调高 MiniMax 的 idle timeout 或为该会话单独指定模型。
- 🟢 **代理 25017 已恢复监听**（此前 closed）；外网直连 tavily / arxiv / github / serpapi 全 200。
- 🟢 **arXiv 1219 窗口 coverage PASS**：12-18 曾漏采 612 篇，本次 1219 窗口未复现，语义错位修复在采集侧已生效。
- 🟢 cron 总览 18 个作业：15 ok / 3 error（Scout NightOps setup timeout、公网 IP Token Plan 上限、memory-weekly-audit 被 gateway 重启打断 —— 后两项为已知长期项）。
- 🟢 Gateway pid 144377，uptime 2d03h03m，RSS 4.25 GB（12-18 区间 4.06–4.32 GB，无持续性增长迹象）。
