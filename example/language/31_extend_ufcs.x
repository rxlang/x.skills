# 31 方法元数据 + extend 扩展方法 + 编译期 UFCS 脱糖
# 扩展方法按类型 id 落方法槽（零反射、零字符串扫描）；UFCS 方法槽优先、全局函数兜底。

# ---- 方法元数据 ----
class Service:
    @route("/svc")
    @inject
    def start(self):
        return "started"

    @serialize("json")
    @attr("cache", True)
    def stop(self):
        return "stopped"

assert Service.__method_attrs__["start"] == {"route": "/svc", "inject": True}
assert Service.__method_attrs__["stop"] == {"serialize": "json", "cache": True}

svc = Service()
assert svc.__method_attrs__["start"]["route"] == "/svc"
assert svc.start.__attrs__["route"] == "/svc"
assert svc.start() == "started"

# ---- extend 扩展用户类（含子类继承）----
class Point:
    def __init__(self, x, y):
        self.x = x
        self.y = y

extend Point:
    def norm2(self):
        return self.x * self.x + self.y * self.y

    @route("/pt/label")
    def label(self):
        return "pt"

p = Point(3, 4)
assert p.norm2() == 25
f = p.norm2            # 读取为绑定方法
assert f() == 25
assert p.label() == "pt"
# 扩展方法元数据合并进 __method_attrs__
assert Point.__method_attrs__["label"]["route"] == "/pt/label"

class Point3D(Point):
    def __init__(self, x, y, z):
        super().__init__(x, y)
        self.z = z

assert Point3D(1, 2, 3).norm2() == 5

# ---- extend 内建类型；同名扩展按类型隔离 ----
extend str:
    def shout(self):
        return self + "!"

extend int:
    def doubled(self):
        return self * 2

extend list:
    def doubled(self):
        return [x * 2 for x in self]

assert "hi".shout() == "hi!"
assert (21).doubled() == 42
assert [1, 2].doubled() == [2, 4]
assert (3).doubled() == 6

# ---- UFCS：x.f(...) 且 f 是顶层函数 -> 方法槽优先，未命中回退全局函数 ----
def twice(x):
    return x * 2

v = 21
assert v.twice() == 42
assert "ab".shout().shout() == "ab!!"

# 同名类方法优先于顶层函数，互不遮蔽
def describe(x):
    return "fn"

class Animal:
    def __init__(self, name):
        self.name = name
    def describe(self):
        return "method:" + self.name

assert Animal("cat").describe() == "method:cat"
assert describe(1) == "fn"

print("31_extend_ufcs OK")
