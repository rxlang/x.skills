# 24 defer：LIFO 执行，正常返回、异常展开、生成器耗尽均触发
log = []

def normal():
    defer log.append("first")
    defer log.append("second")
    return "ok"
assert normal() == "ok"
assert log == ["second", "first"]
log = []

# 异常路径同样执行 defer（LIFO），且不吞掉原异常
def raising():
    defer log.append("cleanup")
    raise ValueError("boom")
caught = False
try:
    raising()
except ValueError:
    caught = True
assert caught and log == ["cleanup"]
log = []

# 生成器耗尽时执行 defer
def gen():
    defer log.append("gen-cleanup")
    yield 1
    yield 2
assert list(gen()) == [1, 2]
assert log == ["gen-cleanup"]
print("24_defer_lifo OK")
