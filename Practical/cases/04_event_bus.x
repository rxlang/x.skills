# cases/04_event_bus.x — 事件总线：反射发现 + 闭包订阅 + 动态分派
class EventBus:
    def __init__(self):
        self.handlers = {}
    def on(self, topic, fn):
        if topic not in self.handlers: self.handlers[topic] = []
        self.handlers[topic].append(fn)
    def emit(self, topic, payload):
        for fn in self.handlers.get(topic, []):
            fn(payload)
    def topics(self):
        return sorted(list(self.handlers.keys()))

bus = EventBus()
received = []
bus.on("user.login", lambda p: received.append("audit:" + p["user"]))
bus.on("user.login", lambda p: received.append("notify:" + p["user"]))
bus.on("order.paid", lambda p: received.append("bill:" + str(p["amount"])))
assert bus.topics() == ["order.paid", "user.login"]
bus.emit("user.login", {"user": "ada"})
bus.emit("order.paid", {"amount": 42})
assert received == ["audit:ada", "notify:ada", "bill:42"]

# 反射触发与内省
assert callable(getattr(bus, "emit"))
assert "on" in dir(bus) and "emit" in dir(bus)
print("04_event_bus OK: " + str(received))
