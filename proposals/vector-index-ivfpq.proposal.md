# 提案：给 memory-lancedb-pro 的 `vector` 列建 IVF-PQ 索引（治本，未落盘）

> 状态：**待 Owner 审阅**。我没有改插件源码，也没有建索引。
> 依据：12-18 实测 —— 插件只建 FTS 文本索引，**从未建向量索引**；
> `@lancedb/lancedb/dist/query.d.ts:417` 明确：没有向量索引时 `vector query` 是
> **flat search**（对库中每个向量做距离比较再排序）。
> 库现状：`data/` 5574 fragment × 1024 维（bge-m3）⇒ 每次 auto-recall 都在做全库暴力余弦。
> 观测吻合：auto-recall 104/104 全部 15s 超时；Gateway CPU 尖峰 320~640%，尖峰期无写入量。

---

## 改哪里

`plugins/memory-lancedb-pro/dist/src/store.js`

### 1) 新增建向量索引的方法（紧挨现有 `createFtsIndex`，约 439 行后）

```js
    async createVectorIndex(table) {
        try {
            const indices = await table.listIndices();
            const hasVecIndex = indices?.some((idx) =>
                idx.indexType === "IVF_PQ" || idx.indexType === "IVF_FLAT" ||
                idx.indexType === "IVF_RQ" || idx.columns?.includes("vector"));
            if (!hasVecIndex) {
                const lancedb = await loadLanceDB();
                // 1024 维必须能被 numSubVectors 整除；5556 行取 32~64 分区。
                await table.createIndex("vector", {
                    config: lancedb.Index.ivfPq({
                        numPartitions: 32,
                        numSubVectors: 8,      // 1024 / 8 = 128 维/子向量
                    }),
                });
            }
        }
        catch (err) {
            // 建索引失败不应阻断插件启动：降级回 flat search。
            console.warn("memory-lancedb-pro: vector index creation failed:", err);
            this._lastVectorIndexError = err?.message ?? String(err);
        }
    }
```

### 2) 在初始化时调用（`initialize()` 里 `createFtsIndex` 之后，约 431 行附近）

```js
        try {
            await this.createFtsIndex(table);
            this.ftsIndexCreated = true;
        }
        catch (err) {
            console.warn("Failed to create FTS index, falling back to vector-only search:", err);
            this.ftsIndexCreated = false;
        }
+       // 新增：向量索引（flat search → ANN）
+       await this.createVectorIndex(table);
```

### 3) 可选：加一个 CLI 子命令，便于**停机后离线建索引**（避免插件运行期占用表）

`dist/cli.js` 里仿照现有 `reindex-fts`（1451 行）加：

```js
    program
        .command("reindex-vector")
        .description("Create the IVF-PQ vector index (flat search -> ANN)")
        .action(async () => {
            try {
                const result = await context.store.createVectorIndex(context.store.table);
                console.log(result ? "✅ vector index created" : "ℹ️ vector index already exists");
            }
            catch (error) {
                console.error("Vector index error:", error);
                process.exit(1);
            }
        });
```

---

## 执行前提与风险（必须逐条确认后再动）

1. **必须停 Gateway**：建 IVF-PQ 索引要**训练**（LanceDB 文档：*"training an IVF PQ index on a large dataset is a slow operation and currently is also a memory intensive operation"*）。
   在 5574 行 × 1024 维上训练，耗时与内存都不可预估（可能数分钟到数十分钟）。
2. **必须先备份**：`~/.openclaw/memory/lancedb-pro/`（`_versions` 810MB + `data` 75MB）。
   训练失败可能留下半成品索引，需要能整体回滚。
3. **磁盘会再涨**：索引要额外空间（IVF-PQ 量化后通常远小于原始向量，但仍需预留）。
   `/mnt/h` 当前只剩 **59G**（阈值 64G，已在线下）⇒ 建索引前先确认空间。
4. **效果需复核**：建完索引后，`retriever` 的 `vectorSearch` 会自动走 ANN，
   需要验证：① auto-recall 超时率是否从 100% 下降；② 召回质量（`minScore`/`hardMinScore`）是否退化；
   ③ `memory_recall` 结果是否仍合理。**量化会损失精度，可能需要下调 `minScore` 或调 `numSubVectors`。**
5. **不要跳过 `recallMode`**：即便建了索引，`recallMode: "summary"` 仍是**零风险、立刻见效**的止血手段，
   建议先上它，再做索引。

---

## 建议顺序（低风险 → 高收益）

| 步骤 | 内容 | 风险 | 预期收益 |
|---|---|---|---|
| 1 | `recallMode: "summary"`（补丁已备妥并 dry-run 通过）| 极低 | 立刻削掉 100% 超时的深度检索 |
| 2 | 插件抽取模型换 `litellm/deepseek-flash`（补丁已备妥并 dry-run 通过）| 低 | 消掉 182 次抽取超时 + cron setup 超时 |
| 3 | 停机 → 备份 → 建 IVF-PQ 向量索引 → 重启 → 复核召回质量 | 中高 | 根治 flat search |
| 4 | 瘦身 `_versions`（1968 manifest / 810MB，旧版从不回收）| 中 | 释放空间 + 缩小扫描面 |

<!-- project: github.com/zpzpzp72/openclaw-backup-scripts -->
