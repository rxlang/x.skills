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

## 示例
- [`example/language/11_oop_class.x`](../example/language/11_oop_class.x)
- [`example/language/12_oop_advanced.x`](../example/language/12_oop_advanced.x)
- [`example/algorithms/07_data_structures.x`](../example/algorithms/07_data_structures.x)

## 实战
- [`Practical/vjs/src/vjs_concepts.x`](../Practical/vjs/src/vjs_concepts.x) + [`Practical/vjs/src/vjs_reflect.x`](../Practical/vjs/src/vjs_reflect.x)（concept + 反射注册表）
- [`Practical/advanced-features/`](../Practical/advanced-features/)（可插拔插件框架）
