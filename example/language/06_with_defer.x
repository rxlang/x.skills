# 06 上下文管理器 with 与 defer（LIFO 逆序清理）
import os

events = []
class Scope:
    def __init__(self, tag): self.tag = tag
    def __enter__(self):
        events.append("enter:" + self.tag)
        return self
    def __exit__(self, et, ev, tb):
        events.append("exit:" + self.tag)
        return False

with Scope("a") as sa:
    events.append("body:" + sa.tag)
assert events == ["enter:a", "body:a", "exit:a"]

# defer：无论正常返回还是异常，按逆序执行
def cleanup():
    order = []
    defer order.append("first")
    defer order.append("second")
    order.append("body")
    return order
assert cleanup() == ["body", "second", "first"]

def cleanup_on_error():
    order = []
    defer order.append("always")
    raise RuntimeError("boom")
try:
    cleanup_on_error()
except RuntimeError:
    pass
# 用文件对象演示 with
p = "/tmp/x_skills_with_demo.txt"
with open(p, "w") as f:
    f.write("hello with")
with open(p, "r") as f:
    assert f.read() == "hello with"
os.remove(p)
print("06_with_defer OK")
