# 05 类型系统：注解、泛型、联合、别名与装箱

## 何时使用
为函数/变量加运行时约束、泛型函数、可空类型与编译期常量。

## 核心规则
- 类型注解不强制静态推导，定位是**运行时约束检查**；`typeof x` 返回类型名字符串。
- 模板字面量类型用反引号：``type ID = `id-${string}` ``（`${...}` 内为类型）；反引号普通字符串不是 shell 调用。
- 数组/泛型注解：`Frag[]`、`list[Frag]`、`list<Frag>` 三种写法等价，注解元数据、`type` 别名绑定与错误文案统一规范化为 `list<Frag>`；后缀可叠加 `Frag[][]`、`(Frag | int)[]`，另有 `dict[K, V]`、`tuple[A, B]`、`set[T]`。`unknown` / `any` 是顶端类型，`unknown[]` 接受任意列表；`type A = unknown` 绑定描述串 `"unknown"`。`satisfies` / `as` / `instanceof` 对容器泛型做运行时逐元素/键值/位置检查，自定义泛型类（`Box<int>`）擦除参数按基类检查。
- `type Num = int | float`、`type MaybeStr = str?` 等类型别名有运行时对象，可用于注解、`isinstance`、`dir`/`getattr`；**联合别名本身不能直接作为 `isinstance` 第二参数**。
- 类型别名**编译期展开**：`type MyInt = int` 后 `42 satisfies MyInt`、`3.7 as MyInt`、`7 instanceof MyInt`、`MyInt(7)` 均按目标类型生效；支持链式别名、联合/可空、注解展开、**先使用后定义**（前向引用）与环别名保护（`type A = B; type B = A` 不死循环）。
- `def identity<T>(value: T) -> T`、`def add<T: Addable>(a: T, b: T)`：带 concept 约束的泛型在调用时校验，自定义类型须具备要求的方法，否则 `TypeError`。
- `x as string` 转换、`v satisfies int` 运行时满足检查、`value!` 非空断言。
- `constexpr LIMIT = 10 * 10` 编译期常量。
- 装箱类型 `Integer` / `Double` / `Boolean` / `String` 与标量自动拆箱；子类可自定义运算符覆盖拆箱。
- **函数类型注解（含接收者）**：`(A, B) -> R`、`fn(x: A, y: B) -> R`、`Recv.(A) -> R`（规范化串中参数标签丢弃、`None → null`）；`satisfies` / `as` / `instanceof` 只校验可调用性与位置 arity（接收者占 1 名额），不校验参数/返回具体类型；联合中的函数类型加括号 `((int) -> int) | None`。详见 [14-reactive-syntax](../14-reactive-syntax/SKILL.md)。
- **`extension type Name = T` 名义新类型** vs `type X = T` 纯别名：前者生成独立运行时类（`.value` / `unwrap()`，算术重包装，`isinstance` 隔离），后者编译期展开无新类型。

## 示例
- [`example/language/13_type_system.x`](../example/language/13_type_system.x)
- [`example/language/33_generic_annotations.x`](../example/language/33_generic_annotations.x)（`Frag[]` / `list[Frag]` / `unknown[]` 泛型注解与运行时检查）
- [`example/language/34_expressive_forms.x`](../example/language/34_expressive_forms.x)（名义新类型 + 接收者函数类型注解）
- [`example/language/36_expressive_patterns.x`](../example/language/36_expressive_patterns.x)（`Yuan.(Yuan) -> Yuan` 与联合函数类型边界）
- [`example/language/22_type_alias_closure.x`](../example/language/22_type_alias_closure.x)（别名编译期展开、前向引用、环保护）
- [`example/language/12_oop_advanced.x`](../example/language/12_oop_advanced.x)（boxing 子类）
- [`example/language/27_boxing_reflection.x`](../example/language/27_boxing_reflection.x)（装箱运算优先与自描述）

## 实战
- [`Practical/vjs/src/vjs_meta.x`](../Practical/vjs/src/vjs_meta.x)（`constexpr` / `type Flag = int`）
