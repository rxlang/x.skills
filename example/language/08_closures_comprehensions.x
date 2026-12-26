# 08 lambda、闭包与推导式 cell 化（每轮迭代独立 cell）
add = lambda x, y: x + y
assert add(2, 3) == 5

def make_counter(start=0):
    n = start
    def inc(step=1):
        nonlocal n
        n = n + step
        return n
    return inc
c = make_counter(10)
assert [c(), c(5)] == [11, 16]

# 推导式自成作用域，内部 lambda 捕获循环变量时每轮独立
fns = [lambda: i for i in range(4)]
assert [f() for f in fns] == [0, 1, 2, 3]
assert [x * x for x in range(5) if x % 2 == 0] == [0, 4, 16]
assert {x: x * 2 for x in ["a", "b"]} == {"a": "aa", "b": "bb"}
assert {x % 3 for x in range(7)} == {0, 1, 2}
assert sum(x for x in range(101)) == 5050
print("08_closures_comprehensions OK")
