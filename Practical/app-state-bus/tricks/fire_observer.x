# 05 订阅注册在另一个文件：fire 的人不需要知道观察者存在
import class app.*
import fire_bus

trace = []
def on_count(nv, ov):
    msg = "observer: " + str(ov) + " -> " + str(nv)
    trace.append(msg)
    print("  " + msg)

stop = watch(fire_bus.count, on_count)
