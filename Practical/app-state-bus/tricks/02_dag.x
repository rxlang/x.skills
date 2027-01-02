# 02 依赖图：写一次 a，整条 computed 链只重算一次；watch 顺便攒历史做时间旅行
import class app.*
import dag_bus
from dag_bus import a, b, c, d, calls, log, guard, undo

def on_d(nv, ov):
    # computed 的 watch 通知发生在脏级联时，参数还是旧快照；想要新值显式读 .value
    print("  d 变更通知，此刻 d.value =", d.value)

def on_a(nv, ov):
    if not guard[0]:
        log.append(ov)

print("初值 d:", d.value)   # computed 首次读才建立整条依赖链
s = watch(d, on_d)
s0 = watch(a, on_a)

a.value = 2
a.value = 3
print("b/c/d:", b.value, c.value, d.value)
print("calc 计算次数:", calls[0], " 多处读 b:", b.value, b.value)
print("a 的历史:", log)
undo()
print("undo 后 a/d:", a.value, d.value, " 历史:", log)
undo()
print("再 undo 后 a/d:", a.value, d.value, " 历史:", log)
s(); s0()
