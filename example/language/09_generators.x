# 09 生成器：yield、惰性求值、next 与生成器表达式
seen = []
def gen(n):
    for i in range(n):
        seen.append(i)
        yield i * i

g = gen(3)
assert seen == []             # 调用时不执行函数体
assert next(g) == 0 and seen == [0]
assert list(g) == [1, 4] and seen == [0, 1, 2]

def fib():
    a, b = 0, 1
    while True:
        yield a
        a, b = b, a + b
it = fib()
assert [next(it) for _ in range(8)] == [0, 1, 1, 2, 3, 5, 8, 13]
assert list(x * 3 for x in [1, 2, 3]) == [3, 6, 9]
print("09_generators OK")
