# 12 并查集 + Kruskal 最小生成树
class DSU:
    def __init__(self, n):
        self.p = list(range(n))
        self.r = [0] * n
    def find(self, x):
        if self.p[x] != x:
            self.p[x] = self.find(self.p[x])
        return self.p[x]
    def union(self, a, b):
        ra, rb = self.find(a), self.find(b)
        if ra == rb: return False
        if self.r[ra] < self.r[rb]: ra, rb = rb, ra
        self.p[rb] = ra
        if self.r[ra] == self.r[rb]: self.r[ra] += 1
        return True

d = DSU(5)
assert d.union(0, 1) and d.union(1, 2) and not d.union(0, 2)
assert d.find(0) == d.find(2) and d.find(3) != d.find(0)

edges = [[0, 1, 1], [1, 2, 2], [0, 2, 3], [2, 3, 4], [0, 3, 10]]
edges.sort(key=lambda e: e[2])
uf = DSU(4)
total, used = 0, 0
for u, v, w in edges:
    if uf.union(u, v):
        total += w
        used += 1
assert used == 3 and total == 7
print("12_union_find OK")
