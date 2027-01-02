# 08 reactive 注册表 + computed 派生服务名：导入顺序即插件注册顺序
import class app.*

registry = reactive({"svc": {}})
names = computed(lambda: list(registry["svc"].keys()))

def register(name, fn):
    d = dict(registry["svc"])
    d[name] = fn
    registry["svc"] = d          # 整体写回才触发键级追踪

def call(name, x):
    return registry["svc"][name](x)
