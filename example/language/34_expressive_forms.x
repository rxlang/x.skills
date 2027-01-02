# 34 表达式化语法与声明式特性
# 覆盖：块表达式(if/when/try)、后缀修饰符(if/unless/while/until)、管道 |> 与 _ 占位、
#       Swift 属性(计算属性/观察器/下标/属性包装器)、by 委托、UFCS、类型类

# ---- 块表达式：if / when / try 都能返回值 ----
def sign(n):
    return if n > 0:
        "positive"
    else:
        "non-positive"
assert sign(5) == "positive" and sign(-1) == "non-positive"

def grade(score):
    return when score:
        case 90:
            "A"
        case 80:
            "B"
        case _:
            "C"
assert grade(90) == "A" and grade(80) == "B" and grade(60) == "C"

def safe_int(s):
    return try:
        int(s)
    except ValueError:
        0
assert safe_int("42") == 42 and safe_int("xx") == 0

# ---- 后缀修饰符：if / unless / while / until ----
logs = []
logs.append("launch") if True
logs.append("fallback") if False
logs.append("go") unless True          # 不执行（= if not）
i = 0
i += 1 while i < 3                     # 后缀 while
j = 0
j += 1 until j >= 2                    # 后缀 until（= while not）
assert logs == ["launch"] and i == 3 and j == 2

# ---- 管道 |> 与 _ 占位 ----
def strip(s):
    return s.strip()
def exclaim(s):
    return s + "!"
assert ("  hi " |> strip |> exclaim) == "hi!"
assert ("hi" |> _.upper() |> (_ + "!")) == "HI!"

def double(x):
    return x * 2
assert (21 |> double) == 42

# ---- Swift 计算属性 + 观察器 ----
class Rect:
    w = 0:
        didSet:
            pass                        # 观察器：此处可用 oldValue
    h = 0:
        didSet:
            pass
    area:                               # 计算属性（只读）
        get:
            return self.w * self.h

r = Rect()
r.w = 3
r.h = 4
assert r.area == 12

# ---- Swift 下标 ----
class Grid:
    subscript(i):
        get:
            return i * 10
        set(v):
            pass

g = Grid()
assert g[3] == 30

# ---- 属性包装器 ----
def Ctx(*args, **kw):
    def make():
        pass
    return make

# 包装器语义见 tests/properties.x：@包装器() 字段 = 初值 → 读写转发 wrappedValue

# ---- by 委托（Kotlin/Dart 风格）----
class BaseGreeter:
    def speak(self):
        return "hello"

class Loud(BaseGreeter) by self.g:
    g = BaseGreeter()                   # 委托字段：self.g

loud = Loud()
assert loud.speak() == "hello"          # 未实现成员转发给委托对象 self.g

# ---- 函数类型带接收者（UFCS）----
def shout(s):
    return s.upper() + "!"
assert "hi".shout() == "HI!"

# ---- 类型类：Functor / Applicative / Monad ----
class Box implements Functor, Applicative, Monad:
    def __init__(self, v):
        self.v = v
    def map(self, f):
        return Box(f(self.v))
    def ap(self, other):
        return Box(self.v(other.v))
    def bind(self, f):
        return f(self.v)

b = fmap(lambda x: x + 1, Box(1))       # Box(2)
c = bind(Box(2), lambda x: Box(x * 10)) # Box(20)
assert isinstance(b, Box) and isinstance(c, Box)

print("EXPRESSIVE_FORMS PASSED")
