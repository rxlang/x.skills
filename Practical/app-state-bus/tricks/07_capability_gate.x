# 07 from * 只拿到公开面；import 模块拿到单例全貌；lazy 首次读才算
import class app.*
from gate_bus import *
import gate_bus

print("公开面:", api(), value.value)
try:
    print(lazy)
except NameError:
    print("lazy 不在 __all__ 里：NameError")

print("首次读 lazy:", gate_bus.lazy.value)
print("再读三次:", gate_bus.lazy.value, gate_bus.lazy.value, gate_bus.lazy.value)
print("boot 计数:", gate_bus.init_hits[0])
print("但模块属性仍可见:", gate_bus._secret.value)

def load_on_demand():
    import gate_bus          # 函数体内 import，用到才解析
    return gate_bus.init_hits[0]

print("按需 import:", load_on_demand())
