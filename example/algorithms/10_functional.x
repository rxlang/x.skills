# 算法：函数式风格（map/filter/reduce、柯里化、组合、惰性管道）
import functools

data = list(range(1, 11))
s = functools.reduce(lambda acc, x: acc + x * x, data, 0)
assert s == 385
assert list(filter(lambda x: x % 2 == 0, data)) == [2, 4, 6, 8, 10]
assert list(map(lambda x: x + 1, [1, 2, 3])) == [2, 3, 4]

def curry2(fn):
    return lambda a: lambda b: fn(a, b)
add = curry2(lambda x, y: x + y)
assert add(3)(4) == 7

def compose(f, g):
    return lambda x: f(g(x))
inc = lambda x: x + 1
dbl = lambda x: x * 2
assert compose(inc, dbl)(5) == 11

# 惰性管道：生成器串联、短路取前 N 个
def naturals():
    n = 1
    while True:
        yield n
        n += 1
evens = (x for x in naturals() if x % 2 == 0)
squares = (x * x for x in evens)
first5 = []
for v in squares:
    first5.append(v)
    if len(first5) == 5: break
assert first5 == [4, 16, 36, 64, 100]
print("10_functional OK")
