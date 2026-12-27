# cases/07_lru_cache.x — 带命中统计的 LRU 缓存（类 + concept + 反射）
concept CacheLike:
    def get(self, key): pass
    def put(self, key, value): pass

class LRU:
    def __init__(self, capacity):
        self.cap = capacity
        self.order = []
        self.store = {}
        self.hits = 0
        self.misses = 0
    def get(self, key):
        if key in self.store:
            self.hits += 1
            self.order.remove(key)
            self.order.append(key)
            return self.store[key]
        self.misses += 1
        return None
    def put(self, key, value):
        if key in self.store:
            self.order.remove(key)
        elif len(self.order) >= self.cap:
            old = self.order.pop(0)
            del self.store[old]
        self.order.append(key)
        self.store[key] = value
    def size(self):
        return len(self.order)

c = LRU(2)
assert isinstance(c, CacheLike) and "get" in CacheLike.__methods__
c.put("a", 1); c.put("b", 2)
assert c.get("a") == 1           # a 变最近使用
c.put("c", 3)                    # 淘汰 b
assert c.get("b") == None and c.get("c") == 3
assert c.size() == 2 and c.hits == 2 and c.misses == 1
print("07_lru_cache OK")
