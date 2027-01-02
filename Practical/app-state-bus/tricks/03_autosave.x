# 03 写状态的人完全不知道有落盘这回事
import autosave_bus
import json

autosave_bus.add("跑回归")
autosave_bus.add("装应用")
print("磁盘内容:", open("_autosave.json", "r").read())
print("内存状态:", autosave_bus.tasks.value)
