# 算法/数据结构：栈、队列、二叉堆、LRU 缓存
class Stack:
    def __init__(self): self.a = []
    def push(self, x): self.a.append(x)
    def pop(self): return self.a.pop()
    def peek(self): return self.a[-1]
    def __len__(self): return len(self.a)

s = Stack(); s.push(1); s.push(2)
assert s.pop() == 2 and s.peek() == 1 and len(s) == 1

import heapq
h = []
for x in [5, 2, 9, 1, 7]: heapq.heappush(h, x)
assert [heapq.heappop(h) for _ in range(5)] == [1, 2, 5, 7, 9]

class LRU:
    def __init__(self, cap):
        self.cap = cap
        self.order = []     # 最旧在前
        self.data = {}
    def get(self, k):
        if k not in self.data: return -1
        self.order.remove(k); self.order.append(k)
        return self.data[k]
    def put(self, k, v):
        if k in self.data:
            self.order.remove(k)
        elif len(self.order) >= self.cap:
            old = self.order.pop(0)
            del self.data[old]
        self.data[k] = v
        self.order.append(k)

c = LRU(2)
c.put(1, 10); c.put(2, 20)
assert c.get(1) == 10
c.put(3, 30)
assert c.get(2) == -1 and c.get(1) == 10 and c.get(3) == 30
print("07_data_structures OK")
