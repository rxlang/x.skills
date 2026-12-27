# cases — 独立实战案例集

12 个各自独立、可直接 `xen run` 的完整实战案例，覆盖标准库与三个原生包。案例 01–10 仅依赖标准库，11–12 需先 `xen add @rxlang/socket` / `@rxlang/openssl`。

| 案例 | 说明 | 主要能力 |
|---|---|---|
| [`01_config_manager.x`](01_config_manager.x) | JSON 配置加载、默认值合并、类型校验 | `json` / `concept` / `isinstance` / 异常 |
| [`02_log_analyzer.x`](02_log_analyzer.x) | 正则提取日志字段 + 分组计数 + Top N | `re.compile` / 分组 / `dict` / `sorted(key=)` |
| [`03_csv_report.x`](03_csv_report.x) | CSV 读取、按组统计均值与最大值 | `csv.read` / `csv.write` / `statistics` |
| [`04_event_bus.x`](04_event_bus.x) | 反射 + 闭包订阅的观察者事件总线 | `lambda` / `getattr` / `dir` / `callable` |
| [`05_state_machine.x`](05_state_machine.x) | 事件驱动状态机 | `match/case` / 类模式 / guard |
| [`06_concurrent_pipeline.x`](06_concurrent_pipeline.x) | 多 worker 并发流水线 + 互斥汇总 | `go` / `chan` / `Lock` / `try/finally` |
| [`07_lru_cache.x`](07_lru_cache.x) | 带命中统计的 LRU 缓存 | `class` / `concept` / `__methods__` |
| [`08_expression_eval.x`](08_expression_eval.x) | 递归下降四则表达式求值器 | `re.finditer` / 递归 / `ZeroDivisionError` |
| [`09_task_pipeline.x`](09_task_pipeline.x) | 增量 DAG 构建流水线 | `buildgraph` / `defer` / 文件指纹 |
| [`10_cli_todo.x`](10_cli_todo.x) | 命令行待办清单（JSON 文件持久化） | `sys.argv` / `json` / `os.path` / `match/case` |
| [`11_http_json_api.x`](11_http_json_api.x) | 自包含 HTTP/JSON REST 服务 | `@rxlang/socket` / `http_response` / `http_request` / `go` |
| [`12_secure_notes.x`](12_secure_notes.x) | AES-GCM 加密笔记存取与篡改检测 | `@rxlang/openssl` / `pbkdf2` / `aes_gcm_*` |

```sh
xen run Practical/cases/01_config_manager.x
xen run Practical/cases/11_http_json_api.x   # 需 xen add @rxlang/socket
xen run Practical/cases/12_secure_notes.x    # 需 xen add @rxlang/openssl
```
