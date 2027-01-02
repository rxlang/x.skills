# Practical — 实战工程

组合多项语言特性与库能力的完整项目，全部为可运行代码。

| 项目 | 说明 | 主要能力 |
|---|---|---|
| [`socket-server/`](socket-server/) | 用 `socket` 写多路由 HTTP/1.1 服务器 + 客户端 | `tcp_server` / `tcp_serve` / `recv` / `send_all` / `http_request` / JSON |
| [`fiso-ipc/`](fiso-ipc/) | 两个独立 `xen` 进程经 FIFO 跨进程通信 + 共享内存/信号量 | `mkfifo` / `fifo_open` / `shm_*` / `sem_*` |
| [`advanced-features/`](advanced-features/) | 反射驱动插件框架、PEG 四则运算求值器、quote+sourcemap 代码生成、buildgraph 增量 DAG | `dir`/`getattr`/`concept`/`__methods__`/`peg`/`quote`/`sourcemap`/`buildgraph` |
| [`vjs/`](vjs/) | 用户自研 **Vue 3 SFC → JS 一对一编译器**，纯 x-lang（含 `src/` 模块与 `xen vjs` CLI） | 五张反射表、`match/case`、`defer`、`hashlib`、`re`、`sourcemap`、`x.json` scripts |
| [`app-state-bus/`](app-state-bus/) | 响应式原语当状态总线（十种奇特用法 + 跨 `.x` 共享状态最小版） | `ref`/`computed`/`watch`、模块缓存单例、`define_model` 双向 wire、`v-for` 生成 IR 树、状态机守卫 |
| [`advanced-features/`](advanced-features/) 的 4 个独立案例 | 反射驱动插件框架、PEG 求值器、quote 代码生成、增量 DAG | `dir`/`getattr`/`concept`/`peg`/`quote`/`sourcemap`/`buildgraph` |
| [`cases/`](cases/) | 14 个独立实战案例：配置管理、日志分析、CSV 报表、事件总线、状态机、并发流水线、LRU 缓存、表达式求值、增量 DAG、CLI 待办、HTTP JSON API、加密笔记、属性元表路由 DI、响应式配置编辑器 | 标准库 + `socket` + `openssl` + 语言内核 `app` + 表达式化语法 |

共 **14 个独立可运行的案例**（`cases/`）外加 5 大实战工程与 4 个高级特性案例。

## vjs 快速体验

```sh
cd Practical/vjs
xen vjs                 # 扫当前目录 *.vue，一对一产出 .js/.css + 自动 index.html
xen vjs --info          # 打印反射指令表、concept 方法集、helper 协议表
xen vjs --dir=app --out=www
xen selftest            # 编译器自身回归
```

完整设计与验证记录见 [`vjs/README.md`](vjs/README.md)。
