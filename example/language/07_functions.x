# 07 函数：默认参数、仅关键字参数、*args/**kwargs、前向引用、递归
def forward(n):
    return helper(n)          # 顶层普通函数提升：定义前即可调用

def helper(n):
    return n * 2
assert forward(21) == 42

def f(a, b=10, *, scale=1):   # * 后的形参只能用关键字传，且须带默认值
    return (a + b) * scale
assert f(1) == 11 and f(1, 2, scale=3) == 9

def varargs(a, *rest, **kw):
    return [a, list(rest), kw]
assert varargs(1, 2, 3, k=4) == [1, [2, 3], {"k": 4}]

def fact(n):
    return 1 if n <= 1 else n * fact(n - 1)
assert fact(6) == 720
print("07_functions OK")
