# 13 扩展能力：属性元表、卫生宏、扩展方法与 UFCS

## 何时使用
给函数/类/字段挂轻量元数据（路由、注入、序列化标记）、消除样板代码、为已有类或内建类型补方法、用统一调用语法串联 helper。

## 属性元表（attributes）
- 轻量元数据装饰器：`@route` `@inject` `@serialize` `@meta` `@attr("name", value)` `@attr(name=value)`。
- 无参形式值为 `True`；带参形式在**定义处求值**后入表；编译期生成 `OP_SET_ATTRS` 写进对象元表，**不执行用户处理器、无独立处理阶段**。
- 查询入口全部是直接查表：
  - 函数 / 类：`f.__attrs__`、`C.__attrs__`；
  - 类字段：`C.__field_attrs__`（字段名 → 属性字典）；
  - 方法：`C.__method_attrs__`（方法名 → 属性字典，`extend` 扩展方法一并合并）；
  - 实例与绑定方法自动转发到其类 / 函数元表，`dir(obj)` 可见这些名字。
- 普通装饰器（未命中上述名字）仍按原有运行时装饰语义执行，可与属性装饰器混用（`@wrap @route(...) def f`）。
- 反射、`cordis`、`util.ServiceLoader`、`proxy` 直接读上述字典，无需额外接口。

## 编译期卫生宏（macro）
```python
macro swap(a, b):
    tmp = a
    a = b
    b = tmp

macro twice(v):
    return v + v
```
- **编译期 AST → AST 展开**（先于作用域分析），宏自身不产生运行时绑定（`dir()` 不可见）。
- 语句宏按语句序列展开；宏体为单条 `return expr` 时作为表达式宏（可嵌套，如 `twice(twice(3))`）。
- **卫生性**：宏体内新绑定的本地名（赋值目标、循环变量、内层 def/class 等）按 gensym 重命名为唯一名字，调用点同名变量不被污染；形参替换为调用点实参 AST，在调用点作用域求值。
- 展开结果参与正常作用域 / 闭包 / 命名检查，可放在函数体、`if`、`for` 中。
- 宏可调用其它宏，但**禁止直接或间接递归**（编译期报错），展开深度上限 16；不支持循环/条件生成代码（不做图灵完备宏系统）。

## 扩展方法（extend）与 UFCS
```python
class Point:
    def __init__(self, x, y):
        self.x = x; self.y = y

extend Point:
    def norm2(self):
        return self.x * self.x + self.y * self.y

extend str:
    def shout(self):
        return self + "!"
```
- `extend Type:` 块内只能定义 `def` 方法；用户类与**内建类型**均支持，子类实例继承基类扩展方法。
- 按**类型 id** 注册进方法槽（用户类用类指针 + 标记位，内建类型用 `ObjType` 小整数），调用按整数 uid + 类型 id O(1) 命中，**零字符串扫描**；不同接收者类型的同名扩展互不影响。
- `p.norm2` 读取返回绑定方法，可独立调用；扩展方法可带属性装饰器，元数据合并进 `Type.__method_attrs__`。
- **UFCS**：若模块顶层存在函数 `f`，`x.f(a)` 编译期打标记（`OP_LOAD_METHOD_SOFT`）：对象有同名方法（类方法 / `extend` 槽 / 内建方法）时按方法调用，未命中才回退为 `f(x, a)`。`set.add`、`cordis.Context.plugin` 等同名方法不会被顶层同名函数遮蔽；`*args` 展开路径保持普通方法派发。

## 上下文关键字与冲突诊断
- `macro` / `extend` 是**语句起始的上下文关键字**，不是保留字：变量、参数、类字段、方法名、属性键、标签（`extend:` / `macro:` 作循环标签）以及语句起始的普通调用表达式都可继续使用这些名字。
- 编译期展开冲突统一报 `编译期展开冲突：…` 并定位到行，不静默覆盖：
  - 宏体不是单表达式 / 宏递归；
  - `extend` 与类已有方法同名 / 重复注册 / 与内建类型已有方法同名；
  - 属性元表与内建特殊名冲突 / 重复声明。
- 运行期兜底：`type()` 动态生成的类编译期看不到已有方法，`extend` 冲突抛「扩展方法冲突」并拒绝覆盖。
- 用法表可查：`xen help attr` / `xen help macro` / `xen help extend` / `xen help ufcs` / `xen help conflict`。

## 与 `extension` 的对比（Swift 风格类型扩展）
- `extension Foo:` / `extension type Foo:`：写入类方法表 `cls->methods`（与扩展槽），支持 `def`、计算属性 `get`/`set`、下标 `subscript`；**不允许新增存储字段**；同一类型多次扩展时**后定义覆盖先定义**。
- `extend Type:`：按类型 id 写入方法槽，仅 `def` 方法；同名冲突（与类已有方法/内建方法/重复注册）编译期拒绝或运行期抛「扩展方法冲突」。
- `extension type Name = T`：生成独立运行时包装类（名义新类型，`isinstance` 隔离），与 `type X = T` 编译期别名不同。
- 详见 [14-reactive-syntax](../14-reactive-syntax/SKILL.md)。

## 已知坑
- 函数对象仍不能任意赋自定义属性（`fn.n = 1` 报错）；元数据统一走属性装饰器写 `__attrs__`。
- 宏在模块顶层定义；宏体内不做图灵完备代码生成。
- `extend` 不能覆盖已有方法（同名即编译期冲突），只能给没有该方法的类型补能力。
- UFCS 只回退到**模块顶层**同名函数。
- 全局边界速查见 [15-boundaries](../15-boundaries/SKILL.md)。

## 示例（全部可运行）
- [`example/language/29_attributes.x`](../example/language/29_attributes.x)（属性装饰器与元表查询）
- [`example/language/30_hygienic_macros.x`](../example/language/30_hygienic_macros.x)（卫生宏、表达式宏、嵌套与作用域）
- [`example/language/31_extend_ufcs.x`](../example/language/31_extend_ufcs.x)（扩展方法、内建类型扩展、UFCS）
- [`example/language/32_context_conflicts.x`](../example/language/32_context_conflicts.x)（上下文关键字与运行期冲突拒绝）
- [`Practical/cases/13_meta_di.x`](../Practical/cases/13_meta_di.x)（元表驱动路由 + 扩展方法 + UFCS 综合案例）

## 参考
- `x-lang/docs/api/LANGUAGE.md` §5.4 / §5.6 / §6.7
- `x-lang/docs/FEATURES.md` §12
