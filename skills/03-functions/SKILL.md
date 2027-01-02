# 03 函数、闭包、推导式、生成器与装饰器

## 何时使用
拆分逻辑、惰性计算、构建高阶 API。

## 核心规则
- `def f(a, b=10, *, scale=1)`：`*` 之后的形参为**仅关键字参数**，须带默认值（必填的仅关键字参数由编译器拒绝，用 `=None` + 函数体校验）。
- 顶层普通函数提升：可在定义前调用（有默认值/装饰器/重名的顶层函数不参与提升）。
- `lambda`、闭包与 `nonlocal`；推导式自成作用域并 **cell 化**，内部函数捕获循环变量时每轮独立（Python 3 语义）。
- `nonlocal` 可跨 `class` 作用域修改外层函数变量：`outer`(cell) → `class body`(freevar 透传) → `方法`(freevar)，即使类体内有同名属性也不冲突；中间类作用域对嵌套函数不可见，但闭包 cell 沿物理父链逐层传递。
- 列表/集合/字典推导式与生成器表达式：`[x*x for x in xs if ...]`、`sum(x for x in xs)`。
- `yield` 生成器惰性执行，`next(g)` 推进，`list(g)` 耗尽；`for/while ... else` 可用。
- 装饰器 `@deco` 可用；**函数对象不支持设置自定义属性**（`fn.n = 1` 报错），用闭包容器共享状态。
- **属性装饰器**：`@route` / `@inject` / `@serialize` / `@meta` / `@attr(name, value)` / `@attr(name=value)` 是轻量元数据，编译期写入对象元表（无注解处理器）：函数/类读 `__attrs__`，类字段读 `__field_attrs__`，方法读 `__method_attrs__`；无参属性值为 `True`，带参在定义处求值；其余装饰器仍按运行时应用，二者可混用。详见 [06 builtins-reflection](../06-builtins-reflection/SKILL.md) 与 [13-extensions](../13-extensions/SKILL.md)。
- **编译期卫生宏 `macro`**：`macro swap(a, b):` 定义，编译期做 AST → AST 展开（先于作用域分析），语句宏按语句序列展开、宏体为单条 `return expr` 时作表达式宏；宏体内新绑定的本地名按 gensym 重命名（不污染调用点同名变量），形参替换为调用点 AST；宏自身无运行时绑定（`dir()` 不可见）；可调用其它宏但**禁止直接/间接递归**（编译期报错），展开深度上限 16；不做图灵完备宏系统。`macro` 是**语句起始上下文关键字**（不是保留字），`macro = 1` / `macro(...)` / 方法名等标识符位置仍可用。宏相关错误统一报 `编译期展开冲突：…`（参数个数、表达式位置用了语句宏、递归、超深、重复定义）。详见 [13-extensions](../13-extensions/SKILL.md)。
- **管道 `|>`**：`x |> f` = `f(x)`、`x |> f(a)` = `f(a, x)`（左侧追加为最后位置参数）、`x |> _.m()` 用 `_` 占位且左侧只求值一次。`nums |> sum()` 会脱糖为 `sum()(nums)` 报错，应写 `nums |> sum`；`strip` / `upper` 等对象方法不是全局函数，须写 `"  hi " |> _.strip() |> _.upper()`（直接写 `|> strip |> upper` 报 `NameError`）。
- **UFCS 与函数类型注解**：`receiver.fn(args)` 方法槽未命中回退顶层 `fn(receiver, args)`；类型注解 `(A, B) -> R` / `fn(A, B) -> R` / `Recv.(A) -> R`，`satisfies` / `as` / `instanceof` 仅检查可调用性与位置 arity（不校验参数/返回具体类型）。详见 [14-reactive-syntax](../14-reactive-syntax/SKILL.md)。
- **类型类**：内建 `Functor` / `Applicative` / `Monad` 接口 + 全局 `fmap`/`ap`/`bind`/`pure` 与 `Monad.then_`（走 `then` 方法，非全局 `then_`）。

## 示例
- [`example/language/07_functions.x`](../example/language/07_functions.x)
- [`example/language/08_closures_comprehensions.x`](../example/language/08_closures_comprehensions.x)
- [`example/language/09_generators.x`](../example/language/09_generators.x)
- [`example/language/10_decorators.x`](../example/language/10_decorators.x)
- [`example/language/29_attributes.x`](../example/language/29_attributes.x)（属性元表：函数/类/字段/方法）
- [`example/language/30_hygienic_macros.x`](../example/language/30_hygienic_macros.x)（AST 卫生宏）
- [`example/language/23_nonlocal_scope.x`](../example/language/23_nonlocal_scope.x)（nonlocal 跨类/多层嵌套）
- [`example/language/25_kwonly_lambda.x`](../example/language/25_kwonly_lambda.x)（仅关键字参数与 lambda）
- [`example/algorithms/10_functional.x`](../example/algorithms/10_functional.x)
- [`example/language/34_expressive_forms.x`](../example/language/34_expressive_forms.x)（管道 / UFCS / 类型类）
- [`example/language/36_expressive_patterns.x`](../example/language/36_expressive_patterns.x)（Functor 规则链 + 管道 + 接收者函数类型）

## 实战
- [`Practical/vjs/src/vjs_api.x`](../Practical/vjs/src/vjs_api.x)（仅关键字参数 `compile_all(*, verbose=)`、门面封装）
