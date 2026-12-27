# 13 拓扑排序（Kahn）与 DAG 最长路
def topo(n, edges):
    deg = [0] * n
    adj = [[] for _ in range(n)]
    for u, v in edges:
        adj[u].append(v)
        deg[v] += 1
    q = [i for i in range(n) if deg[i] == 0]
    order = []
    while len(q) > 0:
        u = q.pop(0)
        order.append(u)
        for v in adj[u]:
            deg[v] -= 1
            if deg[v] == 0: q.append(v)
    return order

edges = [[0, 1], [0, 2], [1, 3], [2, 3], [3, 4]]
order = topo(5, edges)
assert len(order) == 5 and order[0] == 0 and order[-1] == 4
assert order.index(1) < order.index(3) and order.index(2) < order.index(3)

# 有环时无法排出全部节点
assert len(topo(3, [[0, 1], [1, 2], [2, 0]])) == 0
print("13_toposort OK")
