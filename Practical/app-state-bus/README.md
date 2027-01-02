# app-state-bus —— 响应式原语当状态总线

> 语言内核 `app` 模块（`import class app.*`）的**非前端用法**实战集：`ref` / `computed` / `watch` /
> `watch_effect` / `create_app` / `define_model` 不只是做界面，而是当**状态总线、发布订阅、增量引擎、
> 依赖图、IR 树、守卫与服务注册表**用。产出全是内存里的 VNode 树、字符串、SQL 与源码——不生成 `index.html`。

## 为什么成立

x-lang 的**模块缓存是单 VM 内的单例**：把 `ref` / `computed` / `create_app` 实例作为顶层绑定放在一个
`.x` 里，别的文件 `import` 拿到的就是同一个对象。于是"跨文件共享状态"不需要任何框架、ABI 或桥接，
用语言原生的导入导出就完成了。

| 目录 | 内容 |
| --- | --- |
| [`tricks/`](tricks/) | 响应式原语的十种奇特用法：一次性订阅、computed DAG 增量引擎与时间旅行、无按钮持久化、模板树当 IR、VNode.fire 总线、`define_model` 跨文件双向 wire、`__all__` 能力门控、导入顺序即插件注册顺序、`watch` 当状态机守卫、模块级组件单例 |
| [`shared-state/`](shared-state/) | 最小可运行版：状态总线 `bus.x` + 订阅 `observer.x` + 序列化 `report.x` + 只写状态的 `main.x` + 身份验证 `identity.x` |
| [`min_triggers/`](min_triggers/) | 19 个最小触发片段（18 条 + 1 个模块），逐个 `xen run` 复现下面「边界」里的每条现象，输出全部实跑采集 |
| [`边界与现象.md`](边界与现象.md) | 16 组现象的完整版：最小片段 + 真实输出 + 成因 + 写法，含现象速表与速查表 |

配套单文件示例：同一棵 VNode 树渲染成缩进树 / JSON / Markdown / S 表达式 / 事件表，
见 [`example/language/38_vue_render_targets.x`](../../example/language/38_vue_render_targets.x)。

## 运行

```sh
cd Practical/app-state-bus/tricks
xen run 01_once.x          # 01–10 逐个入口
xen run 03_autosave.x && xen run 03_restore.x   # 这两个要按序跑（前者落盘、后者跨进程读回）

cd ../shared-state
xen run main.x             # 跨 .x 共享状态
xen run identity.x         # 验证跨文件拿到的是同一对象
```

> 文件名带编号的是入口，无编号的是被导入的模块（`dag_bus.x` / `autosave_bus.x` / `fire_bus.x` /
> `model_bus.x` / `gate_bus.x` / `locator_bus.x` / `setup_bus.x` / `svc_*.x` / `setup_*.x`）。
> **文件模块名必须与文件名一致**，所以模块文件都不带编号。

## 边界（实测撞出来的，比示例本身值钱）

- **`computed` 的 `watch` 通知早于重算**：回调 `(nv, ov)` 拿到的是**旧快照**（同一进程里 `14 -> 14`）。
  想要新值，在回调里显式读 `d.value` / `names.value`。
- **菱形脏级联会多次通知**：`d` 依赖 `b` 与 `c`、`c` 又依赖 `b`，写一次 `a` 让 `d.value` 连走 4 次。
  落地副作用要去重或幂等。
- **`computed` 首次被读 `.value` 才建立依赖**：没读过就 `watch` 等于没订阅（先读一次再注册）。
- **回调里写同源会让 `ov`/`nv` 错位**：用 `state.value` 加自维护的 `last` 为准，回滚靠 `guard` 挡嵌套通知。
- **回调同步执行在写操作的调用栈里**：落盘、自注销都发生在这次写里，慢回调会拖慢写的一方。
- **`__all__` 只管 `from *`**：`import gate_bus` 后 `gate_bus._secret` 照样可见，别拿它当访问控制的加固层。
- **单例只在同一个 VM 进程内**：跨进程靠 JSON 文件，不是靠 import。
- **模块缓存**：重命名/新增模块文件后若遇到「未知模块」，清掉 `_x_/` 再跑。
- **`VNode.html` 是方法**（`node.html()`），`app.html` 才是字符串属性。
- **原地 `append` 不通知**：`reactive` / `ref(list)` 键级触发，`d.items.append(x)` 不写键——订阅不响，连 `computed` 手动读都是陈旧缓存；整体写回 `d.items = d.items + [x]` 才触发。

每条边界都有可 `xen run` 的最小片段与真实输出，见 [`边界与现象.md`](边界与现象.md) 与 [`min_triggers/`](min_triggers/)。

## 与语言其它部分的关系

| 用法 | 语言机制 |
| --- | --- |
| 状态总线 / 单例 | 模块缓存单例 + 顶层绑定 |
| 增量引擎 / 依赖图 | `computed` 惰性求值与脏级联 |
| 事件总线 | `VNode.fire` + `watch` |
| 双向绑定 | `define_model` 跨文件共享 ref |
| 插件注册顺序 | `import` 语句顺序 + `reactive` 注册表 |
| 状态机守卫 | `watch` 回调回滚 + 后缀修饰符 `until` / `unless` |
| 模板树当 IR | `v-for` 生成 VNode 树 + 自写递归序列化 |

语言侧的语法与边界说明见 [skills/14-reactive-syntax](../../skills/14-reactive-syntax/SKILL.md)
与 [skills/15-boundaries](../../skills/15-boundaries/SKILL.md)。
