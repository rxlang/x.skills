# 32 macro / extend 上下文关键字与展开冲突
#
# macro / extend 只在语句起始的 `macro name(...):` / `extend Type:` 形式才是关键字；
# 变量、参数、类字段、方法名、属性键、标签、语句起始的普通调用表达式都可继续使用这些名字。

macro = 5
extend = "e"
def foo(macro, extend=2):
    return macro + extend
assert foo(1) == 3
assert macro == 5 and extend == "e"

class C:
    macro = 1
    def extend(self):
        return self.macro

c = C()
assert c.extend() == 1
assert c.macro == 1
assert getattr(c, "macro") == 1
assert hasattr(c, "extend")
assert {"macro": 1, "extend": 2}["extend"] == 2

# 语句起始的 lambda 调用不会被误判为宏 / 扩展块
def stmt_calls():
    macro = lambda x: x + 1
    extend = lambda x: x * 2
    macro(1)
    extend(2)
    return macro(2) + extend(3)
assert stmt_calls() == 9

# 标签仍可用
extend:
    for i in range(3):
        break extend
macro:
    for j in range(3):
        break macro

# 语句起始的定义仍按原语法生效
acc = 0
macro inc(v):
    v = v + 1
inc(acc)
assert acc == 1

extend int:
    def tripled(self):
        return self * 3
assert (2).tripled() == 6

# 运行期兜底：type() 动态生成的类编译期看不到已有方法，
# extend 冲突拒绝静默覆盖（抛「扩展方法冲突」）
P = type("P", (object,), {"f": lambda self: 1})
assert P().f() == 1
caught = False
try:
    extend P:
        def f(self):
            return 2
except Exception as e:
    caught = True
    assert "扩展方法冲突" in str(e)
    assert "不静默覆盖" in str(e)
assert caught
assert P().f() == 1

print("32_context_conflicts OK")
