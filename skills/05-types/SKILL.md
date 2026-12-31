# 05 类型系统：注解、泛型、联合、别名与装箱

## 何时使用
为函数/变量加运行时约束、泛型函数、可空类型与编译期常量。

## 核心规则
- 类型注解不强制静态推导，定位是**运行时约束检查**；`typeof x` 返回类型名字符串。
- 模板字面量类型用反引号：``type ID = `id-${string}` ``（`${...}` 内为类型）；反引号普通字符串不是 shell 调用。
- `type Num = int | float`、`type MaybeStr = str?` 等类型别名有运行时对象，可用于注解、`isinstance`、`dir`/`getattr`；**联合别名本身不能直接作为 `isinstance` 第二参数**。
- 类型别名**编译期展开**：`type MyInt = int` 后 `42 satisfies MyInt`、`3.7 as MyInt`、`7 instanceof MyInt`、`MyInt(7)` 均按目标类型生效；支持链式别名、联合/可空、注解展开、**先使用后定义**（前向引用）与环别名保护（`type A = B; type B = A` 不死循环）。
- `def identity<T>(value: T) -> T`、`def add<T: Addable>(a: T, b: T)`：带 concept 约束的泛型在调用时校验，自定义类型须具备要求的方法，否则 `TypeError`。
- `x as string` 转换、`v satisfies int` 运行时满足检查、`value!` 非空断言。
- `constexpr LIMIT = 10 * 10` 编译期常量。
- 装箱类型 `Integer` / `Double` / `Boolean` / `String` 与标量自动拆箱；子类可自定义运算符覆盖拆箱。

## 示例
- [`example/language/13_type_system.x`](../example/language/13_type_system.x)
- [`example/language/22_type_alias_closure.x`](../example/language/22_type_alias_closure.x)（别名编译期展开、前向引用、环保护）
- [`example/language/12_oop_advanced.x`](../example/language/12_oop_advanced.x)（boxing 子类）
- [`example/language/27_boxing_reflection.x`](../example/language/27_boxing_reflection.x)（装箱运算优先与自描述）

## 实战
- [`Practical/vjs/src/vjs_meta.x`](../Practical/vjs/src/vjs_meta.x)（`constexpr` / `type Flag = int`）
