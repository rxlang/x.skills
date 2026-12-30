# 自增/自减运算符：++ / --（前缀返回新值，后缀返回旧值）
i = 1
assert i++ == 1 and i == 2
assert ++i == 3 and i == 3
assert i-- == 3 and i == 2
assert --i == 1 and i == 1

# 作用于属性与下标
class CounterBox:
    def __init__(self, n): self.n = n
b = CounterBox(10)
assert b.n++ == 10 and b.n == 11
assert ++b.n == 12 and --b.n == 11
assert b.n-- == 11 and b.n == 10

xs = [1, 2, 3]
assert xs[1]++ == 2 and xs[1] == 3
assert --xs[2] == 2 and xs[2] == 2

# 表达式中与二元 + 的空格歧义：++ / -- 是词法层独立 token
i = 5
j = i++ + ++i
assert j == 12 and i == 7
assert 1 + +2 == 3 and 5 - -3 == 8
print("28_incdec OK")
