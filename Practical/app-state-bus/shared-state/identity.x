import bus
import observer
import report
from bus import tasks, left, tree_app
print("tasks 同一对象:", tasks == observer.tasks)
print("left 同一对象:", left == bus.left)
print("tree_app 同一对象:", tree_app == bus.tree_app)
print("left 连读三次:", left.value, left.value, left.value)
bus.add("再一条")
print("写后 left:", left.value, " observer.left:", observer.left.value)
