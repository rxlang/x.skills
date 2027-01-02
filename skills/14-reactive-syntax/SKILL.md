# 14 表达式化语法与声明式特性：块表达式、后缀修饰符、管道、Swift 属性/委托/类型类、Vue 响应式原语

## 何时使用
- 让 `if / when / try` 返回值、Ruby 风格后缀条件、F# 风格管道；
- Swift 风格类定义：计算属性、属性观察器、下标、属性包装器、`extension` 类型扩展块与 `extension type` 名义新类型；
- Kotlin / Dart 风格接口委托（`by`）与带接收者的函数调用（UFCS）、函数类型注解 `Recv.(A) -> R`；
- Haskell / Swift 协议式类型类（`Functor` / `Applicative` / `Monad`）；
- Vue 风格响应式 UI（`ref` / `create_app().mount()` / 模板 / `define_model` 双向绑定）。

所有特性均在**语言内核**实现（非标准库包）；`app` 不计入 45 个内置模块名。

## 语法速查

| 特性 | 语法 | 关键语义 |
|---|---|---|
| 块表达式 | `x = if c: ... elif c2: ... else: ...`、`when v: case p: ...`、`try: ... except E as e: ... else: ... finally: ...` | 值为分支最后一个 `ExprStmt`；仅语句级 |
| 后缀修饰符 | `stmt if c`、`stmt unless c`、`stmt while c`、`stmt until c` | `unless = if not`、`until = while not`；可串联 |
| 管道 | `x |> f`、`x |> f(a)`、`x |> _.m()` | 见下方「管道脱糖三规则」 |
| 计算属性 | `area: get: ... set(v): ...` | → `__get_area` / `__set_area` |
| 观察器 | `balance = 0: willSet(nv): ... didSet(old): ...` | 存储属性 + 惰性初始化 + 观察顺序 |
| 下标 | `subscript(i): get: ... set(v): ...` 或 `subscript(i): <直接块>` | → `__getitem__` / `__setitem__` |
| 属性包装器 | `@W(tag="x") field = init` | 首次读惰性构造 `W(tag="x", wrappedValue=init)` |
| 类委托 | `class C(Base) implements I by self.g:` | `by` 只接受 `self.` 路径；仅读取/方法调用转发 |
| 类型扩展块 | `extension Foo:` / `extension type Foo:` | `def` / 计算属性 / 下标；写入类方法表 |
| 名义新类型 | `extension type Meters = float` | 独立包装类，`.value` / `unwrap()`，`isinstance` 隔离 |
| 函数类型 | `(A, B) -> R`、`fn(x: A) -> B`、`Recv.(A) -> R` | 运行时检查可调用性 + 位置 arity |
| 类型类 | `implements Functor, Applicative, Monad` | 全局 `fmap`/`ap`/`bind`/`pure` + `Monad.then_` |
| Vue 原语 | `import class app.*` | `ref`/`reactive`/`computed`/`watch`/`watch_effect`/`define_model`/`create_app`/`h`/`is_ref`/`next_tick` + 类 `Ref`/`Computed`/`Reactive`/`VNode`/`App` |

## 精确语义与脱糖

### 块表达式
- `if` 支持 `elif` 链与可选 `else`；无分支命中且无 `else` 时值为 `None`。
- `when` 是 `match` 的别名，**分支必须 `case` 前缀**（可带 guard / `as` / `|` / `_`），至少 1 个分支；精确匹配（`case 90:` 不匹配 95）。
- `try` 至少要有 `except` 或 `finally`；`finally` 不改变表达式值。
- **分支缩进同列**：`elif:` / `else:`、`case:`、`except:` / `else:` / `finally:` 必须与对应的 `if:` / `when:` / `try:` 起始行**同列缩进**（顶层即顶格 0 空格，函数体内与 `if` 对齐）；多缩进会报 `缩进不匹配：期望 0 空格，得到 2 空格`（数字随起始列变化）。分支体相对分支关键字再缩进一层。
- 分支末尾 `ExprStmt` 隐式转为 `return`（显式 `return` 不受影响）；块表达式只能出现在语句级，括号内不解析缩进块。三元 `a if c else b` 独立；`a if c` 缺 `else` 回退为后缀条件语句。

### 后缀修饰符
- `unless` = `if not`、`until` = `while not`；也有普通语句形式（`unless cond:` / `until cond:`，`unless` 支持 `else`，`until` 不支持）。
- 修饰对象是单条简单语句；多个后缀可串联（`x += 1 if a unless b`）。

### 管道 `|>`（解析期脱糖，左侧只求值一次）
| 写法 | 脱糖 | 说明 |
|---|---|---|
| `x |> f` | `f(x)` | 非调用目标 |
| `x |> f(a, b)` | `f(a, b, x)` | **x 追加为最后位置参数** |
| `x |> _.upper()` | `(lambda _: _.upper())(x)` | 右侧含 `_` → 包 lambda |
- 易错：`nums |> sum()` → `sum()(nums)` 报错，应写 `nums |> sum`；`x |> add(10)` 是 `add(10, x)`，要 `add(x, 10)` 用 `x |> (_ + 10)`；管道后接比较运算符加括号 `assert (x |> f) == y`。
- **对象方法不是全局函数**：`strip` / `upper` 等须写 `_` 占位，如 `"  hi " |> _.strip() |> _.upper()`；直接写 `"  hi " |> strip |> upper` 报 `NameError: 名 'upper' 未定义`。

### Swift 属性
- 访问器参数默认值：`set → value`、`willSet → newValue`、`didSet → oldValue`；可自定义参数名。
- 计算属性可只写 `get`（只读）或 `set`（读取抛 `AttributeError`）；下标只支持 `get` / `set`，直接块等价于只读 `get`。
- 观察器属性后端字段为 `self.__<name>_store`，首次读/写惰性初始化；必须有初值；写入顺序 `willSet(new)` → 写后端 → `didSet(old)`。
- 属性包装器：非元数据装饰器（`@route`/`@inject`/`@serialize`/`@meta`/`@attr` 不算）把字段替换为 `self.__<name>_w`，`get` 中惰性构造并传 `wrappedValue=初值`，读写默认转发 `wrapper.wrappedValue`，可写显式 `get`/`set` 覆盖。
- **边界**：惰性构造发生在**首次读**；若 `obj.__init__` 中首次操作是写且未先读，抛 `AttributeError: ... 没有属性 '__<name>_w'`。应先读一次或不在构造中写入包装器字段。

### 类委托 `by`
- 语法顺序：`class Name([基类...]) [implements I1, I2] [by self.<path>]:`；`by` 后只能 `self.field` / `self.a.b`，脱糖为类属性 `__delegate__ = ["field", ...]`。
- 读取顺序：真实成员（**本类 → 基类链**，跳过接口 stub）→ `__get_<name>` → `__delegate__` 路径转发 → 全链回退（含接口默认实现）；**基类链优先于委托对象**（基类有同名方法时不转发委托）。
- **setter 不转发**，委托仅作用读取与方法调用；委托方法中的 `self` 是**委托对象本身**。
- `implements` 后的名字必须是**已定义的 interface**（写 class 名会报「未找到接口 'X'（需先定义 interface X）」）；`by` 委托可与 `implements` 同时出现，顺序为 `class Name([基类...]) [implements I1, I2] [by self.<路径>]:`。
- 委托路径解析禁止再进入委托（避免委托字段未初始化时自引用递归），故不展开委托对象自身的链式 `by`。

### UFCS 与函数类型注解
- `receiver.fn(args)` 在方法槽未命中时回退顶层 `fn(receiver, args)`（`OP_LOAD_METHOD_SOFT`，方法槽优先，零字符串扫描）。
- 函数类型规范化串：`"(A, B) -> R"` / `"Recv.(A) -> R"`，参数标签 `name: T` 丢弃，`None → null`。
- `satisfies` / `as` / `instanceof` **只检查可调用性 + 位置 arity**（接收者占 1 名额），不校验参数/返回的具体类型；默认值、`*args`/`**kwargs`、`FF_KWONLY`、原生函数、BoundMethod、`__call__` 实例宽松通过。
- 联合/可空中函数类型加括号 `((int) -> int) | None`；返回联合写 `(int) -> (int | str)`。

### 类型类
- 内建 `Functor` / `Applicative` / `Monad` 是接口类（`isInterface=true`）；`isinstance(x, Monad)` 依赖 `implements` 声明。
- 组合子按结构化方法分发（不强制 implements）：`fmap(f, box) = box.map(f)`、`ap(mf, mv) = mf.ap(mv)`、`bind(m, f) = m.bind(f)`、`pure(Cls, v) = Cls.pure(v)` 回退 `Cls(v)`、`Monad.then_(m, f) = m.then(f)`。
- **`then_` 不是全局内置名**，必须写 `Monad.then_`；`then_` 走 `then` 方法而非 `bind`。

### extension / extension type
- `extension [type] Foo:`：语句起始上下文关键字，块内只支持 `def`、计算属性 `get`/`set`、下标（不支持新增存储字段）；用户类写入 `cls->methods` 与 `extMethods`，内建类只写扩展槽；多次扩展时**后定义覆盖先定义**（区别于 `extend` 的冲突拒绝）。
- `extension type Name = T`：生成独立运行时类，含 `__unwrap` / `__init__(self, value)`（幂等解包）/ `unwrap()` / `__str__` / `__repr__`；算术 `+ - * / % ** //` 与反向运算结果重新包装，`== != < <= > >=` 比较底层值不包装；可继续 `extension Name:`；`isinstance` 与 `type X = T` 别名严格区分。
- 一元 `-` 不走 dunder：`Meters(-m.value)`；`str(obj)` 不回调 `__str__`：用 `.value` 或 `obj.__str__()`。

### Vue 响应式原语（`app` 内核模块）
- `import class app.*`：通配导入全部公开符号（跳过 `_` 开头），含函数与类。
- `ref(v)` 读 `.value` 追踪、写触发；`reactive(dict)` 键级追踪，点号/下标等价；`computed(fn)` 惰性 + 脏级联；`is_ref(v)` 判断响应值。
- `watch(src, cb)` **只支持 ref / computed**（cb 收 `(new, old)`），`watch_effect(fn)` 立即执行并自动追踪依赖；二者都返回 `stop()` 取消订阅。
- `define_model(init)` / `defineModel(init)` 返回带 `is_model` 标记的 ref，专供组件 `v-model` 双向 wire（初值取父目标当前值、写回前值相等短路、同对只 wire 一次）。
- `create_app({"setup": fn, "template": str, "components": {...}})`：`setup` 须为**具名函数或 lambda**（字典内不支持 `def():` 内联），只执行一次并按组件 tag 缓存；`app.mount("#")` 返回根 VNode，`app.html` / `app.tree` / `app.force_update()`；`h(tag, props, children)`；`VNode.fire(event, ...)` 同步派发并刷新视图；`next_tick()` 占位。
- 模板：`{{ expr }}` 插值（HTML 转义）、`:attr` / `v-bind:attr`、`@evt` / `v-on:evt`（exec 模式，允许赋值）、`v-bind="obj"` 对象展开、`v-if`、`v-for="x in xs"` / `"(i, item) in xs"` / `"(k, v) in dict"`、`v-model`、组件标签、`<!-- -->` 注释、自闭合标签；void 标签 `input` / `br` / `img` / `hr`；`on_*` 不进 HTML。

## 语言边界矩阵（必读）

| 场景 | 错误写法 | 正确写法 | 原因 |
|---|---|---|---|
| `when` 表达式分支 | `when x: 1: "a"` | `when x: case 1: "a"` | 分支必须 `case` 前缀 |
| 管道调用目标 | `nums \|> sum()` | `nums \|> sum` | Call 追加尾参 → `sum()(nums)` |
| 管道参数顺序 | `x \|> add(10)` 期望 `add(x,10)` | `x \|> (_ + 10)` | x 是最后位置参数 |
| 管道调用方法 | `" hi " \|> strip \|> upper` | `" hi " \|> _.strip() \|> _.upper()` | 方法非全局函数，报 `NameError` |
| 块表达式分支缩进 | `else:` / `case:` 缩进多一格 | 与起始 `if:` / `when:` / `try:` 同列（顶层顶格） | 报 `缩进不匹配：期望 0 空格，得到 2 空格` |
| 字典内 setup | `"setup": def(): return {...}` | `"setup": make` | 字典值不支持内联 `def():` |
| 模板插值 ref | `{{ title }}` | `{{ title.value }}` | 不自动解包，输出 `<VueRef object>` |
| 模板三元 | `cond ? a : b` | `a if cond else b` | 模板表达式是 x-lang 语法 |
| 模板普通 dict | `{{ d.key }}` | `{{ d["key"] }}` | 仅 reactive 代理支持点号 |
| `v-bind` 目标 | `v-bind="attrs"`（attrs 是 ref） | `v-bind="attrs.value"` | 要求 dict |
| `v-if` + `v-for` 同节点 | 用 `v-if` 引用循环变量 | 内层元素写 `v-if` | **v-if 先于 v-for 求值** |
| `watch` 源 | `watch(reactive({...}), cb)` | `watch(ref(...), cb)` | 只支持 ref/computed |
| reactive 容器变更 | `d.items.append(x)` | `d.items = d.items + [x]` | 键级触发，原地变更不通知 |
| 事件闭包 | 复用旧 VNode 的 `fire` | 从当前 `app.tree` 重新查找 | handler 捕获渲染时作用域快照 |
| 类型类 `then_` | `then_(m, f)` | `Monad.then_(m, f)` | `then_` 非全局内置 |
| 委托赋值/路径 | `class C() by g()` | `class C(Base) by self.g:` | 只接受 `self.` 路径；setter 不转发 |
| 包装器构造中写 | `__init__` 直接 `self.x = v` | 先读 `self.x` 或不在构造中写 | 首次读才惰性构造包装器 |
| 函数类型标注 | 期望检查参数/返回类型 | 仅校验可调用 + arity | 运行时结构化检查 |
| 块表达式位置 | `(if c: 1 else: 2)` | `x = if c: 1 else: 2` | 括号内缩进块被抑制 |
| 新类型取负/打印 | `-m` / `str(m)` | `Meters(-m.value)` / `m.value` | 一元 `-` 与 `str()` 不走 dunder |

## 实战配方
- **规则流水线**：名义新类型 + `Functor` 容器 + `x |> fmap(rule)`（`fmap(f, box)` 需 x 为第 2 参，恰好适配管道）+ 后缀修饰符。
- **领域模型**：Swift 计算属性/观察器审计 + `@Wrapper` 规范化字段 + `by` 委托格式化/校验（本类 → 基类链 → 委托对象）。
- **响应式界面**：`setup` 返回扁平绑定字典；状态用 `ref(list)` 整体写回触发；派生用 `computed`；`v-for` 中按稳定业务键（非过滤后索引）回调；组件用 `define_model()` + 父 `v-model` 双向。
- **跨 .x 共享状态**：模块缓存是单 VM 内单例，把 `ref` / `computed` / `create_app` 实例放模块顶层，其它文件 `import` 拿到的就是同一对象——状态总线、发布订阅、增量引擎、依赖图、IR 树、插件注册顺序都能用普通导入导出搭出来，不生成 HTML、不碰前端。完整十例见 [`Practical/app-state-bus/tricks/`](../../Practical/app-state-bus/tricks/README.md)。
- **排错**：`xen help app` / `pipe` / `extension` / `functype` / `unless`；全局边界见 [15-boundaries](../15-boundaries/SKILL.md) 与 `x-lang/docs/api/LANGUAGE.md` §11.10；响应式原语的 16 组现象（通知旧快照、computed 惰性、原地 append 不通知、`__all__` 只管 `from *` 等）每条带最小复现片段与真实输出，见 [`Practical/app-state-bus/边界与现象.md`](../../Practical/app-state-bus/边界与现象.md)。

## 示例与实战（全部可运行）
- [`example/language/34_expressive_forms.x`](../../example/language/34_expressive_forms.x)（语法逐项展示：块表达式 / 后缀 / 管道 / 属性 / 下标 / by / UFCS / 类型类 / extension / 函数类型）
- [`example/language/35_vue_reactive.x`](../../example/language/35_vue_reactive.x)（ref/computed/reactive/watch/watch_effect + 组件模板 + define_model 双向绑定）
- [`example/language/36_expressive_patterns.x`](../../example/language/36_expressive_patterns.x)（组合实战：金额新类型 + 属性包装器 + 观察器审计 + by 委托覆盖 + Functor 管道 + 边界演示）
- [`example/language/37_reactive_todo.x`](../../example/language/37_reactive_todo.x)（Vue 原生 Todo：computed 派生、原生与组件 v-model、v-for 事件作用域快照、watch/stop）
- [`example/language/38_vue_render_targets.x`](../../example/language/38_vue_render_targets.x)（同一棵 VNode 树渲染成缩进树 / JSON / Markdown / S 表达式 / 事件表 + `h()` 手搓 VNode）
- [`Practical/cases/14_reactive_editor.x`](../../Practical/cases/14_reactive_editor.x)（综合案例：配置编辑器，联动属性/委托/扩展/类型类/函数类型/app 模板与响应式订阅）
- [`Practical/app-state-bus/`](../../Practical/app-state-bus/README.md)（响应式原语的十种奇特用法：状态总线 / computed DAG 增量引擎 / 自动落盘 / 模板树当 IR / 事件总线 / 跨文件双向 wire / 能力门控 / 服务注册表 / 状态机守卫 / 组件单例；另含 [`min_triggers/`](../../Practical/app-state-bus/min_triggers/README.md) 最小触发片段集与 [`边界与现象.md`](../../Practical/app-state-bus/边界与现象.md)）

## 参考
- `x-lang/docs/api/LANGUAGE.md` §11（11.1–11.11，含 11.10 边界速查与 11.11 综合实战）
- `x-lang/docs/api/STDLIB.md` §38（`app` 模块 API）
- `x-lang/docs/FEATURES.md` §13
