# 08 插件 B：模块导入顺序决定服务名顺序
import locator_bus
locator_bus.register("shout", lambda x: str(x) + "!")
