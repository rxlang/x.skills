# 算法：BFS / DFS / 拓扑排序 / Dijkstra / 并查集(最小生成树)
from collections import deque

edges = {"A": ["B", "C"], "B": ["D"], "C": ["D", "E"], "D": ["E"], "E": []}

def bfs(g, s):
    q = deque([s]); seen = {s}; order = []
    while q:
        u = q.popleft(); order.append(u)
        for v in g.get(u, []):
            if v not in seen:
                seen.add(v); q.append(v)
    return order
assert bfs(edges, "A") == ["A", "B", "C", "D", "E"]

def dfs(g, s):
    seen = set(); out = []
    def visit(u):
        seen.add(u); out.append(u)
        for v in g.get(u, []):
            if v not in seen: visit(v)
    visit(s)
    return out
assert len(dfs(edges, "A")) == 5

def topo(nodes, deps):
    indeg = {n: 0 for n in nodes}
    adj = {n: [] for n in nodes}
    for u, v in deps:   # u 必须先于 v
        adj[u].append(v); indeg[v] += 1
    q = deque([n for n in nodes if indeg[n] == 0]); out = []
    while q:
        u = q.popleft(); out.append(u)
        for v in adj[u]:
            indeg[v] -= 1
            if indeg[v] == 0: q.append(v)
    return out if len(out) == len(nodes) else None
assert topo(["a", "b", "c"], [("a", "b"), ("b", "c")]) == ["a", "b", "c"]

def dijkstra(g, src):
    # O(V^2) 实现：避免对 (dist, node) 元组做大小比较
    dist = {src: 0}; done = set()
    while True:
        u = None; best = 1e18
        for k, d in dist.items():
            if k not in done and d < best: best = d; u = k
        if u == None: break
        done.add(u)
        for v, w in g.get(u, []):
            nd = best + w
            if nd < dist.get(v, 1e18): dist[v] = nd
    return dist
wg = {"A": [("B", 4), ("C", 2)], "B": [("D", 5)], "C": [("B", 1), ("D", 8)], "D": []}
assert dijkstra(wg, "A")["D"] == 8

class DSU:
    def __init__(self, n): self.p = list(range(n))
    def find(self, x):
        if self.p[x] != x: self.p[x] = self.find(self.p[x])
        return self.p[x]
    def union(self, a, b):
        ra, rb = self.find(a), self.find(b)
        if ra == rb: return False
        self.p[ra] = rb; return True
d = DSU(5)
assert d.union(0, 1) and d.union(1, 2) and not d.union(0, 2) and d.find(2) == d.find(0)
print("03_graph OK")
