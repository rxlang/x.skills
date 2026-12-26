# 02 运算符：算术、位、链式比较、逻辑、成员/身份、可选链与空值合并
x, y = 17, 5
assert x + y == 22 and x - y == 12 and x * y == 85
assert x // y == 3 and x % y == 2 and 2 ** 3 == 8
assert (x & y) == 1 and (x | y) == 21 and (x ^ y) == 20
assert (~0) == -1 and (1 << 4) == 16 and (32 >> 2) == 8

# 链式比较：中间值只求值一次并逐段短路
calls = []
def val(n):
    calls.append(n)
    return n
assert 1 < val(2) < val(3) <= 3
assert 5 > 3 > 1 and not (1 < 2 > 5)

# ?? 仅对 None 取右值；0 / False / "" 都算有值
assert (None ?? 9) == 9 and (0 ?? 9) == 0 and (False ?? 9) == False
side = 0
def bump():
    global side
    side += 1
    return 99
assert (7 ?? bump()) == 7 and side == 0
assert (None ?? bump()) == 99 and side == 1

# 可选链 ?. / ?[ / ?( ：中途为 None 则整链短路
class Node:
    def __init__(self, v): self.v = v
n = Node(Node(7))
nil = None
assert n?.v?.v == 7
assert nil?.v?.x == None and nil?[0] == None and nil?(1) == None
d = {"a": {"b": 42}}
assert d?["a"]?["b"] == 42
assert (1 in [1, 2]) and ("k" not in {}) and (1 is 1)
print("02_operators OK")
