# main.x — 只负责写状态，观察订阅与报告都发生在别的 .x 里
import bus
import observer
import report

print("初始:", bus.snapshot())
print(report.report())
bus.add("装应用")
bus.add("看截图")
print("写后:", bus.snapshot())
print(report.report())
bus.title.value = "空气清单 · 完成"
print("改标题后 tree_app.html:", bus.tree_app.html)
print("最终报告:")
print(report.report())
observer.stop()
bus.add("解绑后不再触发")
print("解绑后 log:", bus.log.value)
