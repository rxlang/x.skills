# 06 内建函数、反射与内建类型方法

## 何时使用
写通用框架、动态分派、序列化、自省工具。

## 核心规则
- 反射：`dir(obj)` `getattr(obj, name[, default])` `setattr` `hasattr` `isinstance` `issubclass`（支持类元组）`type(x)` `id(x)` `callable(x)`；模块本身可 `dir(mod)` / `getattr(mod, name)`。
- 特殊属性：`__name__` `__file__`（主脚本 `__main__`）、`__class__` `__doc__` `__annotations__` `__methods__`（**仅 concept**；interface 与普通类都没有）`__ops__` `__match_args__` `__attrs__` `__field_attrs__` `__method_attrs__`。
- 属性元表（轻量元数据，编译期写入，不走注解处理器）：`f.__attrs__` / `C.__attrs__` 查函数/类属性；`C.__field_attrs__` 为字段名→属性字典；`C.__method_attrs__` 为方法名→属性字典（含 `extend` 扩展方法）；实例与绑定方法自动转发到类/函数元表，`dir()` 可见这些名字。`cordis` / `util.ServiceLoader` / `proxy` 可直接读元表。元表键不得用 `__x__` 内建特殊名、同一目标不得重复声明同一键（编译期报 `编译期展开冲突：…`）。详见 `xen help attr` 与 [13-extensions](../13-extensions/SKILL.md)。
- 自描述：`concept.__methods__` 返回概念方法名列表；`Class.__ops__` / 实例 `__ops__` 返回重载的 dunder 运算名（含内建标量隐式运算），装箱子类自定义运算优先于自动拆箱。
- `isinstance(x, object)` 与 `issubclass(C, object)` 对根类 `object` 成立；`isinstance(Box(7), Integer)`、`issubclass(Box, Integer)` 沿继承链识别装箱子类；布尔与整数仍严格区分。
- 内建：`print` `input` `len` `range` `enumerate` `zip` `sorted(iterable, key=)` `min` `max` `sum` `abs` `all` `any` `isinstance` `open` `compile` `exec` `eval` `locals` `globals` `go` `chan` `make` `Lock` `select` `defer`。
- `exec` / `eval` 接受**代码对象**（需先 `compile(src, filename, mode)`）；`eval` 也接受源码字符串。
- `str` / `list` / `dict` / `set` / `bytearray` 方法详见 `x-lang/docs/api/TYPES.md`；`len(str)` 按码点。

## 已知坑
- `sorted` 对复合元素必须提供 `key=`（tuple/list 无法直接比较）。
- `str.format` 位置占位是 `{0}`；`str.partition` 返回 tuple。
- 函数对象属性不可赋值，用闭包或类实例承载动态状态。

## 示例
- [`example/language/16_reflection.x`](../example/language/16_reflection.x)
- [`example/language/29_attributes.x`](../example/language/29_attributes.x)（属性元表供反射/cordis/ServiceLoader/proxy 直接查）
- [`example/language/18_metaprogramming.x`](../example/language/18_metaprogramming.x)
- [`example/language/27_boxing_reflection.x`](../example/language/27_boxing_reflection.x)（装箱自描述、object 根类）
- [`example/stdlib/08_ast_tokenize_meta.x`](../example/stdlib/08_ast_tokenize_meta.x)

## 实战
- [`Practical/vjs/README.md`](../Practical/vjs/README.md)（五张反射表：指令/修饰符/宏/挂载/HTML 片段）
