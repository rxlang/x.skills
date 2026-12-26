# 13 类型系统：注解、类型别名、联合/可选、泛型、concept 约束、satisfies、非空断言
def greet(name: str, times: int = 1) -> str:
    return ("hi " + name + " ") * times

assert greet("x", 2) == "hi x hi x "

# 类型别名与联合类型（编译期展开 + 运行时类型对象）
type Num = int | float
type MaybeStr = str?
z: Num = 3.5
n: MaybeStr = None
assert z == 3.5 and n == None
assert isinstance(5, int) and isinstance("ok", str)

# 泛型与 concept 约束
concept Addable:
    def __add__(self, other):
        pass

def add<T: Addable>(a: T, b: T) -> T:
    return a + b
assert add(1, 2) == 3 and add("a", "b") == "ab"

# satisfies 与 ! 非空断言
v: int | None = 8
x = v!
assert x + 1 == 9
print("13_type_system OK")
