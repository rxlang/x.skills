# 25 仅关键字参数、lambda 与高阶函数
def scale(x, y, *, factor=1, offset=0):
    return (x + y) * factor + offset

assert scale(2, 3) == 5
assert scale(2, 3, factor=10) == 50
assert scale(2, 3, factor=2, offset=1) == 11

# 必填的仅关键字参数由编译器拒绝，用 =None + 函数体校验
def required_kw(a, *, k=None):
    if k == None:
        raise ValueError("k 必填")
    return a + k
assert required_kw(3, k=4) == 7

# lambda 与闭包捕获
def make_adder(n):
    return lambda x: x + n
add5 = make_adder(5)
assert add5(3) == 8
assert callable(add5)

# 推导式 cell 化：循环变量每轮独立
fs = [lambda: i for i in range(3)]
assert [f() for f in fs] == [0, 1, 2]
print("25_kwonly_lambda OK")
