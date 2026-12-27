# 11 线段树：区间求和与单点更新
class SegTree:
    def __init__(self, n):
        self.n = n
        self.tree = [0] * (4 * n)
    def _build(self, node, l, r, a):
        if l == r:
            self.tree[node] = a[l]
            return
        m = (l + r) // 2
        self._build(node * 2, l, m, a)
        self._build(node * 2 + 1, m + 1, r, a)
        self.tree[node] = self.tree[node * 2] + self.tree[node * 2 + 1]
    def _query(self, node, l, r, ql, qr):
        if qr < l or r < ql: return 0
        if ql <= l and r <= qr: return self.tree[node]
        m = (l + r) // 2
        return self._query(node * 2, l, m, ql, qr) + self._query(node * 2 + 1, m + 1, r, ql, qr)
    def _update(self, node, l, r, idx, val):
        if l == r:
            self.tree[node] = val
            return
        m = (l + r) // 2
        if idx <= m: self._update(node * 2, l, m, idx, val)
        else: self._update(node * 2 + 1, m + 1, r, idx, val)
        self.tree[node] = self.tree[node * 2] + self.tree[node * 2 + 1]

a = [1, 2, 3, 4, 5]
st = SegTree(len(a))
st._build(1, 0, len(a) - 1, a)
assert st._query(1, 0, 4, 1, 3) == 9
st._update(1, 0, 4, 2, 10)
assert st._query(1, 0, 4, 0, 4) == 22
print("11_segment_tree OK")
