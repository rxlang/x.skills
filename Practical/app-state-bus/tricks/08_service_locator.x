# 08 插件式服务定位器：谁 import 谁注册，watch computed 感知新服务
import class app.*
import locator_bus
import svc_a
import svc_b

print("导入顺序 = 服务顺序:", locator_bus.names.value)  # 首次读建立依赖
def on_names(nv, ov):
    print("  服务表通知，当前:", locator_bus.names.value)
s = watch(locator_bus.names, on_names)

print("double(21):", locator_bus.call("double", 21))
print("shout(air):", locator_bus.call("shout", "air"))
locator_bus.register("third", lambda x: x + 7)
print("注册后服务表:", locator_bus.names.value)
print("third(60):", locator_bus.call("third", 60))
s()
