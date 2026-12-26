# vjs_mount.x — 第四张反射表：<index.html> 的组件挂载参数
#
# 自动生成的 index.html 默认对每个组件调 createApp(X).mount('#id')。
# 需要传 props 时，在 MountTable 上加一个 mount_<组件名> 返回 JS 对象字面量字符串。
# MountRegistry 用 dir() 发现、getattr() 分派，没有 if-elif 链、没有第二份清单。
import vjs_util

class MountTable:
    """每个 mount_<Name> 是 createApp 的第二个参数"""

    def mount_Macro(self):
        return '{ label: "hello", count: 2 }'

    def mount_Counter(self):
        return '{ title: "vjs desk" }'

    def describe(self):
        return "MountTable: 每个 mount_<Name> 是挂载 props"

class MountRegistry:
    def __init__(self, private table):
        self.names = []
        self.scan()

    def scan(self):
        for n in dir(self.table):
            if n.startswith("mount_"):
                self.names.append(n[6:])
        self.names.sort()

    def has(self, name):
        return hasattr(self.table, "mount_" + name)

    def lookup(self, name):
        if not self.has(name): return ""
        fn = getattr(self.table, "mount_" + name)
        return fn()

    def supported(self):
        return self.names

    def describe(self):
        lines = []
        for n in self.names:
            fn = getattr(self.table, "mount_" + n)
            lines.append("  " + n + " -> " + fn.__name__ + " " + fn())
        return "挂载参数表（dir 自动发现）:\n" + "\n".join(lines)

def make_registry():
    return MountRegistry(MountTable())
