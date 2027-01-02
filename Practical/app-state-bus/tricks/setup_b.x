# 10 消费方 B：再导入一次，setup 不重跑
import setup_bus
print("  [B] calls:", setup_bus.calls[0], " tree tags:", setup_bus.app.tree.tags())
