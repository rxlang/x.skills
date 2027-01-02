# 包装器其实藏在 __<name>_w，读出来永远是 wrappedValue
class W:
    def __init__(self, wrappedValue=0, tag=""):
        self.wrappedValue = wrappedValue
        self.tag = tag
    def __repr__(self): return "W(" + str(self.wrappedValue) + "," + self.tag + ")"

class C:
    @W(tag="t")
    v = 7
    subscript(i):
        get: return "get:" + str(i)
        set(v): print("  set:", i, v)

c = C()
print("读 v:", c.v, type(c.v).__name__)
print("包装器藏身:", c.__v_w, type(c.__v_w).__name__)
print("下标 get:", c[3])
c[3] = 9
