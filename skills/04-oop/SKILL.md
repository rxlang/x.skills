# 04 面向对象：类、接口、concept、枚举、重载

## 何时使用
建模领域对象、插件契约、结构化约束、运算符重载。

## 核心规则
- `class Dog(Animal)` + `super().__init__(...)`；只按**直接基类**查找（不做 C3 线性化）；多继承需显式 `Base.method(self, ...)`。
- 参数属性：`def __init__(self, private id: int, public name: str, readonly version=1): pass` 自动赋值到 `self.*`；`readonly` 是声明性语义，当前不强制拦截赋值。
- `interface Shape:` + `class Circle implements Shape:` 做**编译期方法齐全检查**；括号形式 `class Circle(Shape):` 只建立继承与反射元数据。
- `concept Drawable:` 声明方法签名 → 运行时结构化检查：`isinstance(obj, Drawable)` / `obj instanceof Drawable`；`Drawable.__methods__` 与 `__methods__ in dir(Drawable)` 可自描述。
- `enum Color: RED = 1 / GREEN / BLUE = 3`。
- 运算符重载：`__add__` `__eq__` `__str__` `__repr__` 等。
- `type(name, bases, dict)` 动态建类；`class Box(Integer)` 装箱子类自动拆箱参与运算。
- **方法元数据**：方法上的 `@route` / `@inject` / `@serialize` / `@attr` 写入函数元表，`C.__method_attrs__`（方法名→属性字典）与 `obj.m.__attrs__` 直接查；`extend` 扩展方法的元数据也合并进 `__method_attrs__`。元表键不得用 `__x__` 内建特殊名、同一目标不得重复声明同一键（编译期报 `编译期展开冲突：…`）。
- **扩展方法 `extend Type:`**：块内只能定义 `def` 方法；按**类型 id** 注册进方法槽（内建类型与用户类均支持，子类实例继承基类扩展方法），支持 `p.norm2` 取绑定方法。零反射、零字符串扫描；不引入 Java 式重载决议、检查异常、注解处理。`extend` 是**语句起始上下文关键字**（不是保留字），`extend = 1` / `extend(...)` / 标签 `extend:` 等位置仍可用。同名冲突编译期报 `编译期展开冲突：…`（同一目标重复注册、与已有类方法/基类方法/内建方法同名，不静默覆盖）；`type()` 动态类等编译期不可判定的目标在运行期抛 `扩展方法冲突` 拒绝覆盖。
- **UFCS**：`x.f(a)` 且 `f` 是模块顶层函数时，编译期在调用点标记——**方法槽优先**（类方法 / `extend` 槽 / 内建方法），未命中才回退为 `f(x, a)`；`set.add`、`cordis.Context.plugin` 等同名方法与顶层函数互不遮蔽。`*args` 展开路径保持普通方法派发。详见 [13-extensions](../13-extensions/SKILL.md)。
- **Swift 属性与下标**：`area: get: ... set(v): ...` → `__get_area` / `__set_area`；`balance = 0: willSet(nv): ... didSet(old): ...`（存储属性 + 惰性初始化）；`subscript(i): get: ... set(v): ...` → `__getitem__` / `__setitem__`；`@W(...) x = v` 属性包装器（首次读惰性构造 `self.__x_w`，转发 `wrappedValue`）。
- **类委托 `by`**：`class C(Base) implements I by self.g:`（只接受 `self.` 字段路径，脱糖 `__delegate__`）；`implements` 后必须是**已定义的 interface**（写 class 名报「未找到接口」）；读取顺序为**本类 → 基类链 → 委托对象**（基类有同名方法时不转发委托，本类方法可覆盖委托）；`implements` 检查放行；setter 不转发，委托方法中 `self` 是委托对象本身。
- **`extension` 与 `extension type`**：`extension Foo:` 重开类型（方法/计算属性/下标写入类方法表，后定义覆盖先定义，无存储字段）；`extension type Meters = float` 生成独立包装类（`isinstance` 隔离，算术重包装）；与 `extend`（只写方法槽、禁止覆盖）互补。详见 [14-reactive-syntax](../14-reactive-syntax/SKILL.md)。

## 示例
- [`example/language/11_oop_class.x`](../example/language/11_oop_class.x)
- [`example/language/12_oop_advanced.x`](../example/language/12_oop_advanced.x)
- [`example/language/31_extend_ufcs.x`](../example/language/31_extend_ufcs.x)（方法元数据 + extend 扩展方法 + UFCS）
- [`example/language/34_expressive_forms.x`](../example/language/34_expressive_forms.x)（Swift 属性/下标/包装器/by 委托/extension）
- [`example/language/36_expressive_patterns.x`](../example/language/36_expressive_patterns.x)（包装器 + 观察器 + 下标 + by 覆盖 + extension 综合）
- [`example/algorithms/07_data_structures.x`](../example/algorithms/07_data_structures.x)

## 实战
- [`Practical/vjs/src/vjs_concepts.x`](../Practical/vjs/src/vjs_concepts.x) + [`Practical/vjs/src/vjs_reflect.x`](../Practical/vjs/src/vjs_reflect.x)（concept + 反射注册表）
- [`Practical/advanced-features/`](../Practical/advanced-features/)（可插拔插件框架）
