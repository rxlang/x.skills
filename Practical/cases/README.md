# cases — 独立实战案例集

14 个各自独立、可直接 `xen run` 的完整实战案例，覆盖语言内核、标准库与三个内置原生包。全部案例仅依赖内置能力（11–12 用内置 `socket` / `openssl`，14 用语言内核 `app` 模块），无需安装包。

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
| [`11_http_json_api.x`](11_http_json_api.x) | 自包含 HTTP/JSON REST 服务 | `socket` / `http_response` / `http_request` / `go` |
| [`12_secure_notes.x`](12_secure_notes.x) | AES-GCM 加密笔记存取与篡改检测 | `openssl` / `pbkdf2` / `aes_gcm_*` |
| [`13_meta_di.x`](13_meta_di.x) | 属性元表驱动路由表 + 扩展方法与 UFCS | `@route` / `@serialize` / `__method_attrs__` / `extend dict` / UFCS |
| [`14_reactive_editor.x`](14_reactive_editor.x) | 响应式配置编辑器：名义新类型 + Swift 属性/包装器/委托 + 类型类管道 + Vue 原生模板与双向绑定 | `extension type` / `@W` / `by self.val` / `fmap` / `\|>` / `app` / `define_model` / `watch_effect` |

```sh
xen run Practical/cases/01_config_manager.x
xen run Practical/cases/11_http_json_api.x   # 无需安装包
xen run Practical/cases/12_secure_notes.x    # 无需安装包
xen run Practical/cases/14_reactive_editor.x # 语言内核 app + 声明式语法综合
```
