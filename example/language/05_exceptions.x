# 05 异常：try/except/else/finally、except E 类型变量、raise/裸 raise、自定义异常
class AppError(Exception):
    def __init__(self, msg, code=500):
        self.message = msg
        self.code = code

def parse(s):
    if s == "":
        raise AppError("empty", 400)
    return int(s)

logs = []
try:
    v = parse("42")
except AppError as e:
    logs.append("err")
else:
    logs.append(f"ok:{v}")
finally:
    logs.append("finally")
assert logs == ["ok:42", "finally"]

# except E（E 为变量）与 (A, B) 元组
E = ValueError
try:
    raise E("bad")
except E as e:
    assert e.type == "ValueError" or "ValueError" in str(e)

try:
    raise KeyError("missing")
except (KeyError, IndexError):
    pass

# 裸 raise 在 except 块中重新抛出
try:
    try:
        parse("")
    except AppError as e:
        assert e.code == 400
        raise
except AppError as e:
    assert e.message == "empty"
print("05_exceptions OK")
