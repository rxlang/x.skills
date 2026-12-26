# 04 模式匹配：match/case（值、序列、映射、类模式、guard、**rest）与 switch/case
class Point:
    def __init__(self, x, y):
        self.x = x
        self.y = y

def describe(v):
    match v:
        case 0:
            return "zero"
        case [a, b]:
            return f"pair {a},{b}"
        case {"kind": "http", "port": p, **rest}:
            return f"http:{p} extra={len(rest)}"
        case Point(1, 2):
            return "origin-neighbor"
        case Point(x, y) if x == y:
            return f"diag {x}"
        case _:
            return "other"

assert describe(0) == "zero"
assert describe([3, 4]) == "pair 3,4"
assert describe({"kind": "http", "port": 8080, "tls": True}) == "http:8080 extra=1"
assert describe(Point(1, 2)) == "origin-neighbor"
assert describe(Point(5, 5)) == "diag 5"
assert describe("x") == "other"

# switch/case（历史形态：case 1, 2: / default:）
def sw(n):
    switch n:
        case 1, 2:
            return "small"
        case 3:
            return "three"
        default:
            return "big"
assert [sw(1), sw(2), sw(3), sw(9)] == ["small", "small", "three", "big"]
print("04_match_switch OK")
