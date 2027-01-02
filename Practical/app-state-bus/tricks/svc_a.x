# 08 插件 A：被 import 的那一刻就把服务注册进总线
import locator_bus
locator_bus.register("double", lambda x: x * 2)
