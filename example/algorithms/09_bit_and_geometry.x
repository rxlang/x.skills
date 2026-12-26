# 算法：位运算技巧与计算几何（凸包 Andrew、线段方向）
def count_bits(n):
    c = 0
    while n:
        n &= (n - 1)
        c += 1
    return c
assert count_bits(255) == 8 and count_bits(0) == 0

def is_power_of_two(n):
    return n > 0 and (n & (n - 1)) == 0
assert is_power_of_two(1024) and not is_power_of_two(12)

def cross(o, a, b):
    return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

def convex_hull(points):
    uniq = {}
    for p in points: uniq[str(p[0]) + "," + str(p[1])] = [p[0], p[1]]
    pts = sorted(list(uniq.values()), key=lambda p: p[0] * 10000 + p[1])
    if len(pts) <= 1: return pts
    lower = []
    for p in pts:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], p) <= 0: lower.pop()
        lower.append(p)
    upper = []
    for p in reversed(pts):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], p) <= 0: upper.pop()
        upper.append(p)
    return lower[:-1] + upper[:-1]
hull = convex_hull([[0, 0], [1, 1], [2, 0], [2, 2], [0, 2], [1, 0]])
keys = [str(p[0]) + "," + str(p[1]) for p in hull]
assert len(hull) == 4 and "0,0" in keys and "2,2" in keys
print("09_bit_and_geometry OK")
