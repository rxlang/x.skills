# 响应式原语的十种奇特用法

> 收录自 x-lang 用户的实战探索（本仓库 `Practical/app-state-bus/tricks/`）。
> 运行：`cd Practical/app-state-bus/tricks && xen run 01_once.x`（逐个入口），
> `03_autosave.x` 与 `03_restore.x` 需按序跑（前者落盘、后者跨进程读回）。

全部基于同一件事：**x-lang 模块缓存是单 VM 内的单例**，`ref` / `computed` / `watch` / `create_app` 实例作为顶层绑定放在一个 `.x` 里，别的文件 `import` 拿到的是同一个对象。于是状态总线、发布订阅、共享派生缓存、依赖图、IR 树都成了普通导入导出，不需要框架、ABI、桥接，更和前端没关系：产出的是内存里的 VNode 树、字符串、SQL 与源码，不生成 `index.html`。

所有脚本都在新版 xen（语言内核 `app` 模块）上实跑过。运行方式：

```sh
cd tricks
xen run 01_once.x
...
xen run 03_autosave.x && xen run 03_restore.x   # 这两个要按序跑
```

文件名带编号的是入口，无编号的是被导入的模块（`dag_bus.x` / `autosave_bus.x` / `fire_bus.x` / `model_bus.x` / `gate_bus.x` / `locator_bus.x` / `setup_bus.x` / `svc_*.x` / `setup_*.x`）。**文件模块名必须与文件名一致**，所以模块文件都不带编号。

---

## 01 一次性订阅：回调里把自己摘掉

`watch` 返回的 `stop()` 在回调内直接调用，`once` 语义白捡：`n.value` 写三次，`hits` 只有 `[1]`。旁边挂一个 `watch_effect` 演示自动依赖收集 —— `eff()` 解绑后，effect 不再打印，但 once 早已自己注销。插件想"只响应一次就退场"，不需要任何注册表。

## 02 computed DAG 作增量引擎 + 时间旅行

`dag_bus.x` 里 `a → b → c → d`（菱形依赖：`d` 同时依赖 `b` 和 `c`，`c` 又依赖 `b`），`calc` 计数看惰性缓存，主脚本在**另一个文件**注册订阅。

```
初值 d: 14
写 a=2 / a=3 → d.value 依次 16/18/20/22
calc 计算次数: 3    多处读 b: 6 6
a 的历史: [1, 2] → undo → a=2, d=18 → 再 undo → a=1, d=14
```

写一次 `a`，整条链上的 `computed` 只在被读时算一次；`watch(a)` 攒的历史让 `undo()` 把状态原样倒回去，`guard` 防止回滚本身再进历史。等于不写调度器就得到增量重算 + 撤销栈。

## 03 没有 save 按钮的持久化

`autosave_bus.x` 里 `watch(tasks, save)`，回调同步 `open(path,"w").write(json.dumps(...))`。主脚本只管 `add()`，完全不知道有落盘这回事：

```
[autosave] 2 项 -> _autosave.json
[autosave] 3 项 -> _autosave.json
磁盘内容: {"tasks":["\u5199\u793a\u4f8b", ...]}
```

`03_restore.x` 是**另起一个进程**读回这份文件，得到 `["写示例","跑回归","装应用"]`。跨进程靠文件，进程内靠模块单例，两者分工干净。

## 04 模板树当 IR：一份树，四种编译目标

用 `v-for` 生成一棵 `<sql><row>...` 的 VNode 树，然后自己写递归：

- `to_sql` → `INSERT INTO task(name) VALUES ('写示例');` …
- `to_sexpr` → `(sql (row 写示例) (row 跑回归) …)`
- `to_md` → Markdown 列表
- `to_lit` → **生成 x 源码字面量** `generated = ['写示例', '跑回归', '看截图', ]`，`compile(src, "<vnode-ir>", "exec")` 拿 code 对象，`exec(code)` 后当前作用域真多出 `generated` 变量

再 `extend VNode:` 挂 `tags()`，用 `a.tree |> _.tags() |> len` 走 F# 管道取树宽。`rows.value` 一改，`force_update()` 后 SQL 跟着多一条 INSERT。Vue 模板方言在这里纯粹是「声明一棵树」的前端无关写法，编译器是你自己的递归函数。

## 05 VNode.fire → 响应式总线

`fire_bus.x` 的模板里 `<button @click='submit()'>` 只做一件事：改 `count`。`fire_observer.x` 在另一个文件注册 `watch`。主脚本从**当前** `app.tree` 找按钮 `fire("click")` 两次：

```
observer: 0 -> 1
observer: 1 -> 2
html: <panel><button>加</button><b>2</b></panel>
```

点一下按钮，三个文件依次反应，全程没有 DOM、没有 `addEventListener`、没有事件总线类。

## 06 define_model 跨文件双向 wire

`model_bus.x` 把 `define_model("空气")` 放在模块顶层，组件 `MyInput` 的 setup 和父 `v-model` 共用它。主脚本 `from model_bus import model` 后：父写 `"67os"` → `<input value="67os">` 和 `<span>` 同步；组件 `inp.fire("input", "来自组件")` → model 与整页同步；`force_update()` 后 `wires` 仍是 `["child"]`，组件 setup 只执行一次。双向绑定在这里是一对跨文件共享的 ref，不是框架内部状态。

## 07 `__all__` 当能力门控，computed 当惰性初始化

`gate_bus.x` 写 `__all__ = ["api", "value"]`，`from gate_bus import *` 只拿到公开面，`lazy` 直接 `NameError`；`import gate_bus` 则能点出内部。首次读 `lazy.value` 才打印 `[lazy] 第 1 次计算`，再读三次 `boot` 计数仍是 1。函数体内 `import gate_bus` 还能做到「用到才解析」。导入面、惰性求值、按需加载三件事，用语言原有规则拼起来就行。

## 08 导入顺序即插件注册顺序

`locator_bus.x` 用 `reactive({"svc": {}})` 作注册表，`computed` 派生服务名列表；`svc_a.x` / `svc_b.x` 被 import 的那一刻各自 `register` 一个 lambda。主脚本按顺序导入：

```
导入顺序 = 服务顺序: ["double", "shout"]
double(21): 42     shout(air): air!
register("third") → 服务表通知，当前: ["double", "shout", "third"]
third(60): 67
```

`watch(names)` 感知新服务，`call(name, x)` 直接从注册表取函数。没有插件清单、没有扫描目录，`import` 语句本身就是注册语句。

## 09 watch 当守卫 + 后缀修饰符

`allowed` 表定义合法转移，非法转移在 `watch` 回调里 `state.value = last[0]` 回滚，`guard` 挡住嵌套通知。跑四次转移后 `违规次数: 2`、最终状态 `完成`；顺手用 Ruby 后缀 `i += 1 until i >= 3` 和 `print("全通过") unless ...` 联动。状态机、守卫、回滚、后缀语法在同一份脚本里。

## 10 setup 只跑一次 = 模块级组件单例

`setup_bus.x` 里 `create_app` 的 `setup` 计数；`setup_a.x` / `setup_b.x` 各自导入，主脚本再 `force_update()`：

```
[setup] 第 1 次执行
[A] calls: 1   [B] calls: 1   tree tags: ["card", "b"]
最终 calls: 1   管道取树宽: 2
```

三个文件共享同一份组件缓存与同一棵树，不用自己写单例类。

---

## 实测撞出来的边界（比示例本身值钱）

- **computed 的 watch 通知早于重算**：回调 `(nv, ov)` 拿到的是旧快照（02 里出现 `14 -> 14`，08 里 `["double","shout"] -> ["double","shout"]`）。想要新值，在回调里显式读 `d.value` / `names.value`。
- **菱形脏级联会多次通知**：`d` 依赖 `b` 与 `c`、`c` 又依赖 `b`，写一次 `a` 让 `d.value` 走 `16/18/20/22` 四次（两条传播路径 × 两次写）。落地副作用要去重或幂等。
- **computed 首次被读 `.value` 才建立依赖**：没读过就 `watch` 等于没订阅，02 与 08 都先读一次再注册。
- **回调里写同源会让 ov/nv 错位**：09 改成以 `state.value` 加自维护 `last` 为准；02 的回滚靠 `guard` 挡嵌套通知。
- **回调同步执行在写操作的调用栈里**：03 的落盘、01 的自注销都发生在这次写里，慢回调会拖慢写的一方。
- **`__all__` 只管 `from *`**：`import gate_bus` 后 `gate_bus._secret` 照样可见，别拿它当访问控制的加固层。
- **单例只在同一个 VM 进程内**：03 的跨进程靠 JSON 文件，不是靠 import。
- **模块缓存**：重命名/新增模块文件后若遇到「未知模块」，清掉 `_x_/` 再跑。
- 全部依赖 `import class app.*`，即带 Vue 原生响应式原语的新版 xen；`app` 是语言内核模块，不占 ABI、不是标准库包、与前端无关。

## 收录建议

可直接整目录放进 `x.skills/Practical/app-state-bus/tricks/`，并在 `Practical/app-state-bus/README.md` 的文件表下补一行索引；`skills/14-reactive-syntax/SKILL.md` 的「跨 .x 共享状态」小节也可加一句指向这里。`xen skills check` 的引用校验只看以 `.x`/`.md`/`.json` 结尾的路径，新增示例不会破坏它。

> 已按此建议收录：目录在 `Practical/app-state-bus/tricks/`，总索引见
> [`Practical/app-state-bus/README.md`](../README.md)，跨文件共享状态的最小版本见
> [`Practical/app-state-bus/shared-state/`](../shared-state/)，同一棵树的多种渲染目标见
> [`example/language/38_vue_render_targets.x`](../../../example/language/38_vue_render_targets.x)。
