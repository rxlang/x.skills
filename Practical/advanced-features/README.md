# advanced-features — x-lang 高级特性实战

| 文件 | 能力组合 |
|---|---|
| [`reflection_plugin.x`](reflection_plugin.x) | `dir()` + `getattr()` + `concept` + `__methods__` + 代理包装 |
| [`peg_calc.x`](peg_calc.x) | `peg` 解析组合子 + `ref` 递归规则 + 语义动作 |
| [`quote_codegen.x`](quote_codegen.x) | `quote.template` + `:ident` / `:raw` 过滤器 + `sourcemap` 映射 |
| [`incremental_pipeline.x`](incremental_pipeline.x) | `buildgraph` 增量 DAG：`plan` / `build` / 指纹传播 |

```sh
xen run Practical/advanced-features/reflection_plugin.x
xen run Practical/advanced-features/peg_calc.x
xen run Practical/advanced-features/quote_codegen.x
xen run Practical/advanced-features/incremental_pipeline.x
```
