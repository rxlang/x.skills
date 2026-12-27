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

## 示例
- [`example/language/07_functions.x`](../example/language/07_functions.x)
- [`example/language/08_closures_comprehensions.x`](../example/language/08_closures_comprehensions.x)
- [`example/language/09_generators.x`](../example/language/09_generators.x)
- [`example/language/10_decorators.x`](../example/language/10_decorators.x)
- [`example/language/23_nonlocal_scope.x`](../example/language/23_nonlocal_scope.x)（nonlocal 跨类/多层嵌套）
- [`example/language/25_kwonly_lambda.x`](../example/language/25_kwonly_lambda.x)（仅关键字参数与 lambda）
- [`example/algorithms/10_functional.x`](../example/algorithms/10_functional.x)

## 实战
- [`Practical/vjs/src/vjs_api.x`](../Practical/vjs/src/vjs_api.x)（仅关键字参数 `compile_all(*, verbose=)`、门面封装）
