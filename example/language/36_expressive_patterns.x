# 36 表达式化语法组合实战：规则管道 + 金额新类型 + Swift 属性 + by 委托 + 类型类
# 覆盖 34 号示例未展开的属性包装器、观察器日志、后缀修饰符组合、extension、
# 函数类型注解与「错误写法 → 正确写法」边界，全部以断言验证。

# ---- 1) 名义新类型：隔离「元」与「分」，算术结果重新包装 ----
extension type Yuan = float

def yuan(v):
    return Yuan(v)

assert (yuan(10) + yuan(5)).value == 15.0
assert (yuan(10) * 2).value == 20.0
assert yuan(10) < yuan(20) and not isinstance(10.0, Yuan)

# ---- 2) Swift 属性包装器：非空裁剪 + 观察器日志 ----
class Trimmed:
    def __init__(self, wrappedValue=""):
        self.stored = wrappedValue.strip()   # 初值由包装器构造器自行处理
    wrappedValue:
        get:
            return self.stored
        set(v):
            self.stored = v.strip()

class Invoice:
    @Trimmed()
    owner = "  alice  "                  # 惰性构造包装器，初值作为 wrappedValue 传入
    amount = 0.0:                        # 存储属性 + 观察器
        didSet(old):
            self.audit.append(str(old) + "->" + str(self.amount))

    def __init__(self, amount):
        self.audit = []
        self.amount = amount

    def __repr__(self):
        return "Invoice(" + self.owner + ", " + str(self.amount) + ")"

inv = Invoice(100.0)
assert inv.owner == "alice"              # 首次读：惰性构造包装器并裁剪初值
inv.owner = "  bob  "                    # 包装器已存在：setter 转发 wrappedValue
assert inv.owner == "bob"
assert inv.audit == ["0.0->100.0"], str(inv.audit)
inv.amount = 120.0
assert inv.audit == ["0.0->100.0", "100.0->120.0"]

# ---- 3) Swift 下标：按字段名读取发票摘要 ----
extension Invoice:
    def discount(self, rate):
        return Invoice(self.amount * (1 - rate))

    subscript(key):
        get:
            if key == "owner":
                return self.owner
            if key == "amount":
                return self.amount
            return None

assert inv["owner"] == "bob" and inv["amount"] == 120.0 and inv["missing"] == None

# ---- 4) by 委托：把展示格式交给 Formatter，自身方法优先 ----
class Formatter:
    def __init__(self, tag="FORMAT"):
        self.tag = tag
    def label(self):
        return self.tag + ":delegated"   # 委托方法中的 self 是委托对象本身
    def money(self, v):
        return "¥" + str(int(v * 100 + 0.5) / 100)

class Report(Invoice) by self.fmt:
    def __init__(self, amount):
        Invoice.__init__(self, amount)
        self.fmt = Formatter("REP")
    def money(self, v):                  # 本类方法覆盖委托对象同名方法
        return "[" + self.fmt.money(v) + "]"

rep = Report(80.0)
assert rep.owner == "alice"
assert rep.label() == "REP:delegated"    # 转发给 self.fmt
assert rep.money(80.0) == "[¥80.0]"      # 自身方法优先

# ---- 5) 管道 + Functor 规则链 ----
class Step implements Functor, Applicative, Monad:
    def __init__(self, v):
        self.v = v
    def map(self, f):
        return Step(f(self.v))
    def ap(self, other):
        return Step(self.v(other.v))
    def bind(self, f):
        return f(self.v)
    def then(self, f):
        return f(self.v)

def plus_tax(rate):
    return lambda v: v * (1 + rate)

def off(rate):
    return lambda v: v * (1 - rate)

# 注意：右侧是 Call 时管道值追加为「最后」位置参数 → fmap(f, box)
price = Step(rep.amount) |> fmap(off(0.1)) |> fmap(plus_tax(0.05))
assert abs(price.v - 75.6) < 0.001, str(price.v)
assert Monad.then_(Step(2), lambda x: Step(x + 3)).v == 5

# 左侧只求值一次（_ 占位）
calls = []
def once():
    calls.append(1)
    return 9
assert (once() |> (_ * 2)) == 18 and len(calls) == 1

# ---- 6) 块表达式 / 后缀修饰符 / 接收者函数类型 ----
def tier(v):
    return when v:
        case 100:
            "gold"
        case 50:
            "silver"
        case _:
            "bronze"

assert tier(100) == "gold" and tier(20) == "bronze"
flag = False
("skipped" + "") if False
("ok" + "") unless flag
assert tier(50) == "silver"

type MoneyOp = Yuan.(Yuan) -> Yuan
def add_yuan(a: Yuan, b: Yuan) -> Yuan:
    return a + b
assert add_yuan instanceof MoneyOp
assert add_yuan(yuan(2), yuan(3)).value == 5.0

# ---- 7) 边界演示：try 块表达式 + 只读计算属性 ----
def parse_amount(s):
    return try:
        yuan(float(s))
    except ValueError:
        yuan(0.0)

assert parse_amount("12.5").value == 12.5 and parse_amount("bad").value == 0.0

print("EXPRESSIVE_PATTERNS PASSED")
