# 22 类型别名：编译期展开（链式/联合/前向/注解）+ 运行时名
type MyInt = int
assert (42 satisfies MyInt) == 42
assert (3.7 as MyInt) == 3
assert (7 instanceof MyInt)
assert isinstance(5, MyInt)
assert MyInt(7) == 7

# 类型不满足时 satisfies 抛 TypeError
satFailed = False
try:
    _ = 3.7 satisfies MyInt
except TypeError:
    satFailed = True
assert satFailed

# 链式别名
type Int2 = MyInt
assert (9 satisfies Int2) == 9
assert (8 instanceof Int2)

# 联合别名
type Num = int | float
assert (3.7 satisfies Num) == 3.7
assert (7 satisfies Num) == 7
assert ("x" instanceof Num) == False

# 前向引用别名（先使用后定义）
assert (13 satisfies LaterInt) == 13
type LaterInt = int

# 注解中的别名展开
def f(x: MyInt) -> Num:
    return x + 1
assert f(2) == 3

# 环别名不死循环
type LoopA = LoopB | int
type LoopB = LoopA | float
assert (3 satisfies LoopA) == 3
print("22_type_alias_closure OK")
