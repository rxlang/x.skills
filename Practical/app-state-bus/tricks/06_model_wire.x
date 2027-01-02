# 06 父写 -> 视图，组件 fire -> model -> 视图，双向都落在同一个跨文件 ref 上
import class app.*
import model_bus
from model_bus import model

print("初值:", model.value, " html:", model_bus.app.html)
model.value = "67os"
print("父写后:", model.value, " html:", model_bus.app.html)

inp = model_bus.find(model_bus.app.tree, "input")
inp.fire("input", "来自组件")
print("组件写后:", model.value, " html:", model_bus.app.html)

model_bus.app.force_update()
print("force_update 后 wires:", model_bus.wires, " child_setup 只执行一次")
