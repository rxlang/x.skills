# 01 词法、字面量与运算符

## 何时使用
写表达式、字面量、字符串处理、条件判断、链式比较、可选链。

## 核心规则
- 注释 `#` 到行尾；缩进块（无大括号）。
- 数字：`0xFF` `0b1010` `0o77` `1_000_000` `3.14e-2`。**不支持 `1j` 复数字面量**。
- 字符串：双/单引号、三引号 `"""..."""`、原始串 `r"..."`、插值 `f"..."` 与 `rf"..."`（均支持 `rf`/`fr`）、反引号字符串（普通文本，含 `${...}` 时是模板字面量类型；**不是 shell 调用**，也不做命令替换）。
- 普通引号字符串里的 `${` 是字面文本，不触发插值；插值只用 `f"..."` 的 `{}`；反引号里 `${` 未闭合报「插值未闭合」并定位到 `${` 所在行列。
- 标识符与属性名仅支持 ASCII（`[A-Za-z_][A-Za-z0-9_]*`），中文不能作标识符/属性名（编译期报字符与码点）；字符串与注释不受限。
- 字符串 `len` / 下标 / 切片 / 迭代均按 **Unicode 码点**；`bytearray` / `bytes` 按字节。
- 容器：`[1,2]` `(1,2)` `{"k":1}` `{1,2}`；`{**d1, **d2}` 字典展开（后者覆盖）。字典常规写入保插入序，但**键顺序不承诺**（`json.loads` 按键名排序输出），需要稳定顺序用 `sorted(d.keys())`。
- 运算符：算术、位运算、链式比较（逐段短路、中间值只求值一次）、`in` / `is`。
- 自增/自减：`++x` / `--x` / `x++` / `x--`（C 语义，前缀返回新值、后缀返回旧值），可作用于变量、属性、下标；`++` / `--` 是词法层独立运算符，`a + +b` 与 `a - -b` 无歧义。
- `??` 空值合并：仅 `None` 取右值，`0` / `False` / `""` 都算有值，左非空时右侧不求值。
- 可选链 `?.` `?[` `?(`：任一环节为 `None` 则整链短路返回 `None`。

## 已知坑
- `str` 没有 `.size()`，用 `len(s)`；`str.partition()` 返回 **tuple** 而非 list；`str.format` 用 `{0}` 位置占位。
- 元组与列表之间**不支持大小比较**（`sorted` 对 tuple/list 列表需给 `key=` 或用标量键）。
- `**kwargs` 可声明但不能在调用点用 `fn(*args, **kw)` 展开字典；转发用显式关键字。
- 字节字面量 `b"abc"` 不可用，用 `bytearray("abc")` 或 `bytes` 对象。
- `go` 是关键字，不能作为变量名/函数名。

## 示例
- [`example/language/01_lexical_literals.x`](../example/language/01_lexical_literals.x)
- [`example/language/02_operators.x`](../example/language/02_operators.x)
- [`example/language/28_incdec.x`](../example/language/28_incdec.x)（++/-- 自增自减）
- [`example/language/14_collections.x`](../example/language/14_collections.x)
- [`example/language/15_strings_regex.x`](../example/language/15_strings_regex.x)

## 实战
- [`Practical/vjs/src/vjs_util.x`](../Practical/vjs/src/vjs_util.x)（字符串/转义组合逻辑）
