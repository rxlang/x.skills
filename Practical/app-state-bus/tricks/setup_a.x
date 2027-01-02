# 10 消费方 A：拿到的是同一个 app 实例
import setup_bus
print("  [A] calls:", setup_bus.calls[0], " html:", setup_bus.app.html)
