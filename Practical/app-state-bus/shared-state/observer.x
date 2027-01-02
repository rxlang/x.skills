# observer.x — 订阅在别的模块注册，写操作发生在 main.x
import class app.*
from bus import tasks, left, log

def on_tasks(nv, ov):
    print("  [observer] tasks:", ov, "->", nv, " left:", left.value)
    log.value = log.value + ["tasks " + str(ov) + "->" + str(len(nv))]

stop = watch(tasks, on_tasks)
print("  [observer] 订阅已注册, 初值 left:", left.value)
