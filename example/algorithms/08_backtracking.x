# 算法：回溯（全排列、子集、N 皇后）
def permutations(a):
    out = []
    def bt(path, rest):
        if len(rest) == 0: out.append(list(path)); return
        for i in range(len(rest)):
            path.append(rest[i])
            bt(path, rest[:i] + rest[i + 1:])
            path.pop()
    bt([], list(a))
    return out
assert len(permutations([1, 2, 3])) == 6

def subsets(a):
    out = []
    def bt(i, path):
        if i == len(a): out.append(list(path)); return
        bt(i + 1, path)
        path.append(a[i]); bt(i + 1, path); path.pop()
    bt(0, [])
    return out
assert len(subsets([1, 2, 3])) == 8

def n_queens(n):
    res = []
    cols = set(); d1 = set(); d2 = set()
    def bt(r, path):
        if r == n: res.append(list(path)); return
        for c in range(n):
            if c in cols or r - c in d1 or r + c in d2: continue
            cols.add(c); d1.add(r - c); d2.add(r + c); path.append(c)
            bt(r + 1, path)
            path.pop(); cols.remove(c); d1.remove(r - c); d2.remove(r + c)
    bt(0, [])
    return res
assert len(n_queens(4)) == 2 and len(n_queens(8)) == 92
print("08_backtracking OK")
