# 跨 .x 共享状态：最小可运行版本

> 收录自 x-lang 用户的实战探索（本仓库 `Practical/app-state-bus/shared-state/`）。
> 运行：`cd Practical/app-state-bus/shared-state && xen run main.x`
> （可选 `xen run identity.x` 验证对象身份）。

x-lang 跨 `.x` 共享状态示例（纯语言内，跑在 VM 里）。

| 文件 | 作用 |
| --- | --- |
| `bus.x` | 状态总线：`ref` / `computed` / `create_app` 实例 / 动作 |
| `observer.x` | 在另一个模块注册 `watch` 订阅 |
| `report.x` | 自定义序列化，产出 Markdown，不依赖 `a.html` |
| `main.x` | 只写状态，联动其余模块 |
| `identity.x` | 验证跨文件拿到的是同一对象 |

## 关键点

- 模块缓存是单 VM 内单例：`import bus` 后 `bus.tasks` 与 `from bus import tasks` 拿到**同一个对象**（`identity.x` 用 `==` 验证）。
- 派生值（`computed`）在别的文件里读同一个实例，缓存也共享。
- `create_app` 实例放进模块顶层后，别的文件可以直接读 `bus.tree_app.html`——**不需要 DOM**，产出的是内存里的 VNode 树。
- 订阅在 `observer.x` 注册，写操作在 `main.x` 发生；`observer.stop()` 后不再触发。
- 自定义序列化（`report.x` 的 `to_md`）把 VNode 树渲染成 Markdown，比 `a.html` 更适合做报告。
