# vjs_macro.x — 第三张反射注册表：<script setup> 编译期宏
#
# 新增一个 defineXxx 宏 = 在 MacroTable 上加一个 mac_<name>。
# MacroRegistry.scan() 用 dir() 自动发现，expand() 用 getattr() 动态分派，
# 同样没有 if-elif 链、没有第二份支持清单。
# 宏展开是纯编译期行为：产物里不出现 defineProps/defineEmits 等名字。
import vjs_util

class MacroTable:
    """每个 mac_<name> 把一个 defineXxx 调用翻成 __sfc__ 字段/setup 绑定"""

    def mac_props(self, arg):
        return {"field": "props", "value": arg}

    def mac_emits(self, arg):
        return {"field": "emits", "value": arg}

    def mac_options(self, arg):
        return {"field": "options", "value": arg}

    def mac_expose(self, arg):
        return {"field": "expose", "value": arg}

    def mac_model(self, arg):
        return {"field": "model", "value": arg}

    def describe(self):
        return "MacroTable: 每个 mac_<name> 是一个 defineXxx 宏"

class MacroRegistry:
    def __init__(self, private table):
        self.names = []
        self.scan()

    def scan(self):
        for n in dir(self.table):
            if n.startswith("mac_"):
                self.names.append(n[4:])
        self.names.sort()

    def has(self, name):
        return hasattr(self.table, "mac_" + name)

    def expand(self, name, arg):
        if not self.has(name):
            vjs_util.die("vjs: 不支持的编译器宏 'define" + name + "'，可用: " + ", ".join(self.names))
        fn = getattr(self.table, "mac_" + name)
        return fn(arg)

    def supported(self):
        return self.names

    def describe(self):
        lines = []
        for n in self.names:
            fn = getattr(self.table, "mac_" + n)
            lines.append("  define" + n[0].upper() + n[1:] + " -> " + fn.__name__)
        return "宏表（dir 自动发现）:\n" + "\n".join(lines)

def make_registry():
    return MacroRegistry(MacroTable())
