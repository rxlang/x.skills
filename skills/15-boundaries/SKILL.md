# 15 语言边界与排错手册：症状、成因与正确写法

## 何时使用
写新代码、review、把其它语言（Python / Swift / Kotlin / Ruby / F# / Vue / JS）习惯迁移到 x-lang、或遇到「为什么这里不生效 / 报错 / 输出不对」时，先查本页。

> 原则：x-lang 是**动态类型 + Python 风格语法**的语言，特性落地强调「轻量、编译期可判定、不牺牲快反射与 JIT 性能」。很多看似「标准行为」的机制（C3 MRO、dunder 一元运算、JS 三元、注解处理器、props 机制）并不存在，或有明确边界。

> 报错先看错误行下的 **`↳ 提示: ...`**：常见错误（import-kind 写错、管道裸方法名、名义新类型被 `fmap`、中缀运算符 `satisfies` 被换行拆开、块分支写在一行等）会按出错参数与出错行上下文动态给出正确写法，如 `kind 是导入筛选器：改成 import func app.ref`、`管道右侧不是全局函数，写 _.strip()`、`这一行以 satisfies 开头——它是中缀运算符，把左操作数连过来写成 左 satisfies 右`。提示表在 `x-lang/src/error_tips.cpp`；未命中时再查下表。

## 一、症状 → 原因 → 解法（高频排错表）

| 症状 | 原因 | 解法 |
|---|---|---|
| `AttributeError: '<Cls>' 没有属性 '__<x>_w'` | 属性包装器在**首次读**时惰性构造；`__init__` 直接写包装器字段时实例尚未创建 | 先读一次 `self.<x>` 触发构造，或不在 `__init__` 写入，使用字段初值 |
| `AttributeError: 'dict' 没有属性 'foo'` | 模板/普通代码里对普通 `dict` 使用点号读键 | 用下标 `d["foo"]`；只有 `reactive()` 代理支持点号/下标等价 |
| `TypeError: 不支持的二元运算: int 和 list`（管道中） | `x |> f(a)` 把 x 追加为**最后**位置参数 | 要放首参用 `x |> (_ + a)` 或 `f(x, a)`；`nums |> sum()` 写 `nums |> sum` |
| `NameError: 名 'upper' 未定义`（管道中） | `strip` / `upper` 等对象方法不是全局函数，右侧名称按全局名查找 | 用 `_` 占位方法调用：`"  hi " |> _.strip() |> _.upper()` |
| 编译错误 `缩进不匹配：期望 0 空格，得到 2 空格` | 块表达式的 `else:` / `elif:` / `case:` / `except:` 与起始行不同列（顶层须顶格） | 把分支关键字移到与 `if:` / `when:` / `try:` 同列；分支体再缩进一层 |
| `<template>` 报 `期望 ')'，但得到 '?'` | 模板表达式按 x-lang 语法解析，不支持 C/JS `? :` | 写 `a if cond else b` |
| 模板显示 `<VueRef object>` | 模板不对 ref 自动拆箱 | 写 `{{ r.value }}`、`:attr='r.value'`、`v-bind='d.value'` |
| 模板 `v-if` 引用 `v-for` 变量报 `NameError` | 同节点 `v-if` **先于** `v-for` 求值 | 把 `v-if` 放到 `v-for` 内部的元素上 |
| 改了 `reactive` 字典里列表但视图不刷新 | `reactive` 是键级追踪，原地 `append` 不触发 | 整键写回 `d.items = d.items + [x]`，或改用 `ref(list)` 写 `items.value = ...` |
| `watch 目前支持 ref/computed 作为 source` | `watch` 不支持 reactive 字典作为源 | 传 `ref` / `computed`，或改用 `watch_effect(fn)` 自动追踪任意依赖 |
| `watch_effect` 的 `stop()` 后仍触发 | 旧版本 effectId 不匹配（已修复） | 使用当前 `xen`；`watch` 与 `watch_effect` 均返回 `stop()` |
| `NameError: 名 'then_' 未定义` | `then_` 未注册为全局内置 | 写 `Monad.then_(m, f)`（走 `then` 方法） |
| 编译错误 `期望块结束，但得到 NUMBER` | `when` 表达式分支漏 `case` | 每个分支写 `case 模式:` |
| `编译错误: 装饰/类体内 ...` 或字典内 `def():` 报 `期望 '}'` | 字典值中不支持内联 `def(): ...` | 用顶层具名函数或 `lambda` 作为 `setup` / 回调 |
| `by 后只能是 self.字段 路径` | `by` 只接受 `self.field` / `self.a.b` | 把委托实例挂到 `self.<字段>`，写 `class C(Base) by self.g:` |
| 给委托对象属性赋值无效 | `by` 委托只作用读取与方法调用，setter 不转发 | 在本类显式定义 `__set_<name>` 或直接操作委托字段 |
| `by` 委托的方法没被调用 | 读取顺序是**本类 → 基类链 → 委托对象**，基类有同名方法时**不转发**委托 | 去掉基类的同名方法，或在本类显式定义该方法覆盖 |
| `extension` 块报「不支持新增存储字段」 | `extension` 只接受 `def`、计算属性、下标 | 存储字段写在原类中；扩展用计算属性派生 |
| `编译期展开冲突` / `扩展方法冲突` | `macro` 递归、元表键冲突、`extend` 覆盖同名方法或重复注册 | 换名或改用 `extension`（后定义覆盖先定义） |
| `UnboundLocalError` | 读了未赋值局部变量（含分支未覆盖 / `del` 后） | 先初始化；`del` 之后不可再读同名局部 |
| 一元 `-m` 不生效 / `str(obj)` 没调 `__str__` | 一元 `-` 与 `str()` 不走运行时 dunder 分派 | 用 `Meters(-m.value)`、`obj.__str__()` 或显式取 `.value` |
| `fn.n = 1` 报错 | 函数对象不支持设置任意自定义属性 | 元数据用 `@route`/`@attr` 写 `__attrs__`，状态用闭包容器 |
| `with Lock():` 无效 | `Lock()` 没有 `__enter__` / `__exit__` | 用 `acquire()` / `release()` |
| `defer: cleanup()` 报错 | `defer` 后直接跟表达式，没有冒号 | 写 `defer cleanup()` |
| `isinstance(6.0, Meters)` 为 True（期望 False） | 用了 `type Meters = float` 纯别名 | 用 `extension type Meters = float` 生成独立运行时类 |
| `f satisfies (int) -> str` 匹配了 `(str) -> int` | 函数类型只查可调用性与位置 arity，不查参数/返回类型 | 需要具体类型校验时在函数体/调用点手动检查 |
| `fn` 作为参数在定义前调用报未定义 | 顶层函数提升对默认值/装饰器/重名函数不生效 | 调整定义顺序或去掉阻碍提升的修饰 |

## 二、按主题的完整边界

### 控制流与表达式
- 块表达式（`if` / `when` / `try`）只在语句级；值为分支最后一个 `ExprStmt`（隐式 return）；括号内的 INDENT 被抑制。
- 块表达式分支缩进：`elif:` / `else:`、`case:`、`except:` / `else:` / `finally:` 必须与起始 `if:` / `when:` / `try:` 同列（顶层 0 空格，函数体内与起始行对齐），否则报 `缩进不匹配：期望 N 空格，得到 M 空格`。
- `when` / `match` 分支必须 `case` 前缀，精确匹配；`switch` 是历史形态（`case 1, 2:` / `default:`）。
- 后缀 `if / unless / while / until` 修饰单条简单语句，可串联；三元 `a if c else b` 缺 `else` 回退为后缀条件语句。
- `for / while ... else` 仅自然结束（未 `break`）时执行；`defer` 按 LIFO，正常/异常/生成器耗尽均触发。

### 类、接口与方法扩展
- 继承只按**直接基类**查找，不做 C3 线性化；多继承同名方法需 `Base.method(self, ...)`。
- 参数属性 `private` / `public` / `readonly` 中，`readonly` 是声明性语义，**当前不强制拦截赋值**。
- `interface` + `implements` 做编译期方法齐全检查；括号基类 `class C(I):` 只建立继承与反射元数据。`by self.g` 放行检查。`implements` 后必须是已定义的 interface（写 class 名报「未找到接口 'X'」）。
- `extend Type:` 按类型 id 注册到方法槽，禁止覆盖已有方法；`extension Foo:` 写入类方法表（含计算属性/下标），后定义覆盖先定义；`UFCS` 只回退到**模块顶层**同名函数，方法槽始终优先，`*args` 展开保持普通派发。
- 属性元表键不得用 `__x__` 内建特殊名；同一目标重复声明同一键报 `编译期展开冲突`。
- 宏是 AST → AST 编译期展开，禁止直接/间接递归，深度上限 16，不支持循环/条件生成代码，宏自身无运行时绑定。

### 类型系统
- 注解是**运行时约束检查**，不做静态推导；`unknown` / `any` 为顶端类型。
- `Frag[]` / `list[Frag]` / `list<Frag>` 等价并规范化为 `list<Frag>`；容器注解逐元素检查，自定义泛型类擦除参数按基类检查。
- `type X = T` 编译期展开（无新运行时类型，支持前向引用与环保护）；联合别名本身不能直接作为 `isinstance` 第二参数。
- `extension type Name = T` 生成独立包装类（`isinstance` 隔离）；算术结果重包装、比较透传底层值；一元 `-` / `str()` 不走 dunder。
- 函数类型 `(A, B) -> R` / `fn(A, B) -> R` / `Recv.(A) -> R`：只校验可调用性 + 位置 arity，默认值/vararg/kwonly/原生函数/BoundMethod/`__call__` 实例宽松。

### 响应式原语与模板（`app` 内核模块）
- `app` 是语言内核模块，**不计入 45 个标准库模块名**；`import class app.*` 通配导入公开符号与类。
- `ref.value` 追踪/触发；`reactive` 键级追踪（点号/下标等价，原地容器变更不通知）；`computed` 惰性 + 脏级联。
- `watch` 仅 ref/computed；`watch_effect` 自动追踪；均返回 `stop()`；`define_model()` 供组件 `v-model` 双向 wire（父目标须 ref/computed，子 setup 须有 `is_model` ref）。
- 模板：x-lang 表达式语法（`a if c else b`）、普通 dict 用下标、ref 写 `.value`、`v-bind` 要 dict、同节点 `v-if` 先于 `v-for`、`@evt` 闭包捕获渲染时作用域快照；组件无 props 机制、同 tag 共享 setup 绑定缓存；多行模板串需显式 `+` 拼接；`next_tick()` 占位。
- **`computed` 的 `watch` 通知早于重算**：回调 `(nv, ov)` 拿到的是**旧快照**（同一进程里出现 `14 -> 14`），要新值就在回调里显式读 `.value`。
- **`computed` 首次被读 `.value` 才建立依赖**：没读过就 `watch` 等于没订阅——先读一次再注册。
- **菱形依赖会多次通知**：`d` 依赖 `b`、`c`，`c` 又依赖 `b`，写一次源会让 `d` 连走 4 次；落地副作用要去重或幂等。
- **回调里写同源会让 `ov`/`nv` 错位**：用 `state.value` 加自维护的 `last` 为准，回滚靠自维护标志挡嵌套通知。
- **回调同步执行在写操作的调用栈里**：落盘、自注销都发生在这次写里，慢回调会拖慢写的一方。
- **`VNode.html` 是方法**（`node.html()`），`app.html` 才是字符串属性；`VNode` 的字段是 `tag` / `props` / `children`。
- **`__all__` 只管 `from *`**：`import mod` 后 `mod._secret` 照样可见，不能当访问控制层。

### 命令、包与平台
- 工具链命令是 `xen`，源码后缀 `.x`，IR 缓存落在 `_x_/`；文档检索用 `xen skills search`（`xen search` 是包检索）。
- 内置模块口径：**45 个内置模块名**（43 顶层 + `os.path` / `urllib.parse`），含一体编译的 `fiso` / `socket` / `openssl`；`app` 单独算语言内核。
- `macro` / `extend` / `extension` / `app` 是语句起始的上下文关键字，不是保留字，可作变量名、字段、方法名与标签。
- 平台：bionic（Android/Termux）下 `fiso` 不支持 SysV 信号量/IPC、POSIX mqueue 与 `shm_open`（调用抛 `OSError`）；bionic 与 glibc 的 `.so` 不通用。

## 三、CLI help 速查

```sh
xen help unless       # unless / until 与后缀修饰符
xen help pipe         # |> 管道与 _ 占位
xen help extension    # extension 块 / 名义新类型
xen help functype     # 函数类型注解与运行时检查
xen help app          # Vue 原生响应式原语与模板
xen help attr / macro / extend / ufcs / conflict   # 元表、宏、扩展方法
```

## 四、参考
- 语法边界总表：`x-lang/docs/api/LANGUAGE.md` §11.10、`x-lang/docs/FEATURES.md` §13
- [14-reactive-syntax](../14-reactive-syntax/SKILL.md)（表达式化语法与响应式原语）
- [13-extensions](../13-extensions/SKILL.md)（冲突诊断口径）
- [05-types](../05-types/SKILL.md)（类型别名与泛型注解）
