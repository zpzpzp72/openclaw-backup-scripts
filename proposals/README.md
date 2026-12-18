# 待 Owner 批准的 openclaw.json 补丁（2026-12-18）

两个补丁都已用 `openclaw config patch --dry-run` 验证通过（schema=true, resolvability=true, resolvabilityComplete=true），
**尚未应用**（改 openclaw.json 需 Owner 批准）。

## 1) memory-lancedb-pro-llm-switch.patch.json —— 抽取模型换 litellm
把插件的 smart-extraction LLM 从 `ollama/qwen3:4b-instruct` 换成 `deepseek-flash`（litellm）。
- `plugins.entries.memory-lancedb-pro.config.llm`:
  - model: `qwen3:4b-instruct` → `deepseek-flash`
  - baseURL: `http://172.18.160.1:11434/v1` → `http://192.168.31.231:4000/v1`
  - apiKey: `ollama` → `${LITELLM_MASTER_KEY}`（Gateway 进程 env 中已确认存在；插件 resolveEnvVars 支持该写法）
  - timeoutMs: `120000` → `30000`
- 依据：同形状 prompt 实测 ollama 130s 超时 / 5016 token 直接 400；litellm 0.38~0.89s 且支持 JSON 模式。
- 一刀解决：Gateway 高 CPU(238%)、cron isolated setup 超时(60s watchdog)、`公网IP` job 连续失败、记忆抽取全失效。

## 2) fallback-tail-swap.patch.json —— 全局 fallback 末位换掉 ollama
把 `agents.defaults.model.fallbacks` 与 8 个 agent entry 的 fallback 链**末位**
`ollama/qwen3:4b-instruct` → `litellm/deepseek-flash`。
- 涉及：defaults + main/orchestrator/scout/coder/life/finance/health/work，共 9 处。
- 依据：ollama server 运行时 n_ctx=4096（直连 /api/ps 实测），openclaw.json 里写的 262144 只是元数据；
  排在末位意味着一旦前面全挂，会把会话 ctx 钉死在 4096 并必然 400。

## 应用方式
```
openclaw config patch --file proposals/memory-lancedb-pro-llm-switch.patch.json
openclaw config patch --file proposals/fallback-tail-swap.patch.json
```
建议先备份 `~/.openclaw/openclaw.json`，应用后跑 `scripts/session-health-checker.py` 复核
（预期：全局链末位地雷从 9 条降到 0，job 级隐患从 7/15 降到 0），再跑一次 `/health/readiness`。
