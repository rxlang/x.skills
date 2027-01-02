# 14 表达式化语法与声明式特性：块表达式、后缀修饰符、管道、Swift 属性/委托/类型类、Vue 响应式原语

## 何时使用
- 让 `if / when / try` 返回值、Ruby 风格后缀条件、F# 风格管道；
- Swift 风格类定义：计算属性、属性观察器、下标、属性包装器；
- Kotlin / Dart 风格接口委托（`by`）与带接收者的函数调用（UFCS）；
- Haskell / Swift 协议式类型类（Functor / Applicative / Monad）；
- Vue 风格响应式 UI（`ref` / `create_app().mount()` / 模板 / `define_model` 双向绑定）。

## 核心规则

### 块表达式（Swift / Kotlin）
- `x = if cond: ... else: ...`、`x = when subj: case v: ... case _: ...`、`x = try: ... except T as e: ... else: ... finally: ...` 的值 = **分支最后一个表达式语句**。
- `when` 是 `match` 的别名，表达式形式分支必须用 `case` 前缀；**精确匹配**（`case 90:` 只匹配 90，不匹配 95）。
- 只在**语句级**可用（括号内 INDENT 被抑制，不能在子表达式位置写缩进块）；单行三元 `a if c else b` 不受影响。
- 缺 `else` 的 `if c:` 块表达式取不到分支时值为 `None`。

### 后缀修饰符（Ruby）
- `stmt if cond` / `stmt unless cond`（= `if not cond`）/ `stmt while cond` / `stmt until cond`（= `while not cond`）。
- `unless` / `until` 也有普通语句形式（`unless cond:` / `until cond:` + `else:`）。
- **优先级提示**：`assert (x |> f) == y` —— 管道之后直接写 `==` 会先被当作语句结束，需要括号。

### 管道 `|>`（F# / Elixir）
- `x |> f`：`f` 非调用目标时 `f(x)`；`x |> f(a)`：**x 追加为最后一个位置参数**。
- `_` 占位左侧值（**只求值一次**）：`x |> _.upper() |> (_ + "!")`。

### Swift 属性（解析期脱糖为 `__get_x` / `__set_x` / `__will_x` / `__did_x` 方法）
- 计算属性：`area: get: return self.w * self.h`（`set(v)` 可选；只写 `set` 时读取抛 `AttributeError`）。
- 观察器：`name = "": willSet(new_value): ... didSet: ...`（仍是存储属性，惰性初始化；`didSet` 内可用 `oldValue`）。
- 下标：`subscript(i): get: ... set(v): ...` 脱糖为 `__getitem__` / `__setitem__`。
- 属性包装器：`@Ctx(timeout=30) conn = "db"` —— 字段变为包装器实例，读写转发 `wrappedValue`。
- 类体内 `name:` 冒号形式与标签语句区分（类体内不会解析为标签）。

### 类委托 `by`（Kotlin / Dart）
- `class C(Base) by self.g:` —— **只能是 `self.字段` 路径**；未实现的成员转发给 `self.g`。
- `implements` 的编译期"方法齐全"检查对委托放行（委托对象上有同名成员即视为已实现）。
- 查找顺序：跳过接口基类的 stub → 委托对象 → 完整基类链回退。

### 带接收者的函数调用（UFCS）
- `receiver.fn(args)` 在 `fn` 方法槽（类方法 / `extend` 槽 / 内建方法）未命中时回退 `fn(receiver, args)`；`OP_LOAD_METHOD_SOFT` 实现，零字符串扫描。

### 类型类（Functor / Applicative / Monad）
- 内建接口类：`class Box implements Functor, Applicative, Monad:` 需实现 `map(f)` / `ap(other)` / `bind(f)`。
- 组合子：`fmap(f, box)`、`ap(mf, mv)`、`bind(m, f)`、`pure(Cls, v)`（回退 `Cls(v)`）、`then_(m, f)`。

### Vue 响应式原语（语言内核 `app` 模块，非标准库包）
- `import class app.*` 通配导入全部公开符号（跳过 `_` 开头）。
- `ref(v)`：读 `r.value` 追踪、写触发；`reactive(dict)`：键级追踪，点号与下标等价；`computed(fn)`：惰性 + 脏级联。
- `watch(src, cb)` / `watch_effect(fn)`；`define_model(init)` 返回带 `is_model` 标记的 ref。
- `create_app({"setup": fn, "template": str, "components": {...}})` + `app.mount("#")` 返回根 VNode；`setup()` 只执行一次（结果缓存）。
- 模板：`{{ expr }}` 插值、`:attr` / `v-bind:attr`、`@evt` / `v-on:evt`（表达式允许赋值）、`v-bind` 对象展开、`v-if`、`v-for="x in xs"`（含 `(k, v) in dict`）、`v-model`。
- 组件 `v-model` 与 `define_model()` 双向 wire：**初值取父目标当前值**；写回前值相等短路（不会形成 fwd/back 回环）。
- `VNode.fire(event, ...)` 同步派发并刷新所属 app；文本节点在 `children` 里是 `str`，查找元素 VNode 需按 `tag` 递归。
- 字典字面量里的多行模板串需要显式 `+` 拼接（不支持隐式相邻字符串拼接）。

### 类型扩展与名义新类型（extension / extension type）
- `extension Foo:` 或 `extension type Foo:`：重开类型块，支持 `def` 方法、`get`/`set(v)` 计算属性、`subscript` 下标（复用脱糖为 `__get_*`/`__set_*`/`__getitem__`）。用户类成员写入 `cls->methods`（属性分发可见），内建类型只写扩展槽；不支持新增存储字段。
- `extension type Name = T`：名义新类型（opaque newtype）——独立包装类（区别于 `type X = T` 纯别名）。`.value` / `.unwrap()` 取值、`Meters(m)` 幂等构造、`isinstance` 类型隔离；算术双向运算结果重新包装、比较直接作用于底层值；可再 `extension Meters:` 扩展。
- 一元 `-` 不走运行时 dunder（既有规则），用 `Meters(-m.value)` 或方法替代；`str(obj)` 不回调 `__str__`，用 `.value` 取值。

### 函数类型注解（含接收者）
- 三种写法：`(A, B) -> R`、`fn(A, B) -> R`、Kotlin 接收者形式 `Recv.(A) -> R`（参数标签 `name: T` 可选）。
- `__annotations__` 规范化串为 `"(A, B) -> R"` / `"Recv.(A) -> R"`；接收者函数类型值仍是普通函数，调用时首参传接收者。
- `satisfies` / `as` / `instanceof` 运行时检查：验证可调用性（含 `__call__` 实例）及普通字节码函数位置参数 arity（接收者占 1 个名额；默认值/vararg 宽松）。
- 返回联合类型写 `(A) -> (B | C)`；外层 `|` 与函数类型混用时给函数类型加括号 `((int) -> int) | None`。

## 已知边界
- 块表达式不能写在括号子表达式里；`v-for` 与 `v-if` 同节点时 v-for 先展开（v-if 可引用循环变量）。
- 组件暂无 props 机制（数据经 `setup` 闭包或全局 ref 传递）；同 tag 组件在同一 app 内共享 setup 绑定。
- `next_tick()` 为占位（同步刷新模型）。

## 示例
- [`example/language/34_expressive_forms.x`](../../example/language/34_expressive_forms.x)（块表达式 / 后缀修饰符 / 管道 / 计算属性 / 观察器 / 下标 / by 委托 / UFCS / 类型类 / extension 块与新类型 / 函数类型注解）
- [`example/language/35_vue_reactive.x`](../../example/language/35_vue_reactive.x)（ref/computed/reactive/watch/watch_effect + 组件模板 + define_model 双向绑定）
