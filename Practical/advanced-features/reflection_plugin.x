# advanced-features/reflection_plugin.x — 反射驱动的可插拔命令注册表
# 与 vjs 的五张反射表同源思路：新增能力只需加一个 on_<name> 方法，零 if-elif 链。
class CommandTable:
    """由 dir() 自动发现 on_<name> 方法，getattr() 动态分派"""
    def on_add(self, args):
        return args[0] + args[1]
    def on_mul(self, args):
        return args[0] * args[1]
    def on_join(self, args):
        return "-".join(args)
    def commands(self):
        return sorted([n[3:] for n in dir(self) if n.startswith("on_")])

class AuditProxy:
    """包装命令表，记录每次分派"""
    def __init__(self, inner):
        self.inner = inner
        self.calls = []
    def dispatch(self, name, args):
        self.calls.append(name)
        fn = getattr(self.inner, "on_" + name)
        return fn(args)

concept CommandHandler:
    def commands(self):
        pass

tb = CommandTable()
assert isinstance(tb, CommandHandler)
assert "commands" in CommandHandler.__methods__
assert tb.commands() == ["add", "join", "mul"]

proxy = AuditProxy(tb)
assert proxy.dispatch("add", [3, 4]) == 7
assert proxy.dispatch("mul", [6, 7]) == 42
assert proxy.dispatch("join", ["a", "b", "c"]) == "a-b-c"
assert proxy.calls == ["add", "mul", "join"]
print("reflection_plugin OK: " + str(tb.commands()))
