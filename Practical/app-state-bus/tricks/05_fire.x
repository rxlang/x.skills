# 05 从当前 app.tree 找按钮并 fire，观察三个文件的连锁反应
import fire_bus
import fire_observer

btn = fire_bus.find(fire_bus.app.tree, "button")
print("按钮 on_click:", "on_click" in btn.props)
btn = fire_bus.find(fire_bus.app.tree, "button")
btn.fire("click")
btn = fire_bus.find(fire_bus.app.tree, "button")
btn.fire("click")
print("count:", fire_bus.count.value)
print("html:", fire_bus.app.html)
print("trace:", fire_observer.trace)
fire_observer.stop()
