# 12 实战目录导览

`Practical/` 收录需要组合多项语言/库能力的完整工程：

| 项目 | 说明 |
|---|---|
| [`Practical/socket-server/`](../Practical/socket-server/) | 用 `socket` 写 HTTP/TCP 服务器：路由、静态文件、并发、优雅退出 |
| [`Practical/fiso-ipc/`](../Practical/fiso-ipc/) | 用 `fiso` 做跨进程通信：pipe/FIFO/共享内存 + 信号量 |
| [`Practical/advanced-features/`](../Practical/advanced-features/) | x-lang 高级特性实战：反射驱动插件框架、PEG 解释器、quote 代码生成、增量构建 |
| [`Practical/cases/13_meta_di.x`](../Practical/cases/13_meta_di.x) | 属性元表驱动路由表 + `extend dict` 扩展 + UFCS 链式调用 |
| [`Practical/cases/14_reactive_editor.x`](../Practical/cases/14_reactive_editor.x) | 响应式配置编辑器：`extension type` + Swift 属性/包装器/`by` 委托 + 类型类管道 + Vue 原生 `app` 模板与双向绑定 |
| [`Practical/vjs/`](../Practical/vjs/) | 用户自研 **Vue 3 SFC → JS 一对一编译器 vjs**，纯 x-lang 编写，含 `src/` 模块与 `xen vjs` CLI |
| [`Practical/app-state-bus/`](../Practical/app-state-bus/) | 响应式原语当状态总线：模块单例共享状态、`computed` DAG 增量引擎、自动落盘、模板树当 IR、事件总线、跨文件双向 wire、状态机守卫、服务注册表 |
| [`Practical/vjs/README.md`](../Practical/vjs/README.md) | vjs 完整设计、五张反射表、CLI 参数与浏览器验证说明 |
| [`Practical/cases/`](../Practical/cases/README.md) | 14 个独立可运行的实战案例（配置管理、日志分析、CSV 报表、事件总线、状态机、并发流水线、LRU 缓存、表达式求值、增量 DAG、CLI 待办、HTTP JSON API、加密笔记、属性元表路由 DI、响应式配置编辑器） |

## vjs 亮点（AI 学习 x-lang 的高级范例）
- 五张反射注册表由 `dir()` 自动发现 + `getattr()` 动态分派，无第二份清单、无 if-elif 链；
- `concept` / `implements` / 结构化约束 + `__methods__` 自描述；
- `match/case` 栈式 HTML → dict 节点 → Vue 3 render 串；`defer` 管理 `v-for` 局部变量作用域；
- `hashlib.sha256` 出 `data-v-*` scopeId，`sourcemap` 出 Source Map v3，`re` 偏移与切片同为码点语义；
- `x.json` scripts 注册 `xen vjs` / `xen selftest`，`src/vjs_selftest.x` 为编译器自身回归（**须在 `Practical/vjs/` 目录运行**，它按相对路径找 `Branch.vue` 与 `vue.runtime.esm-browser.js`）。
