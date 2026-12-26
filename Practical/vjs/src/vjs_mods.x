# vjs_mods.x — 反射驱动的事件/按键修饰符表
#
# 第二张反射注册表：新增一个修饰符 = 在 ModifierTable 上加 mod_<name>。
# apply() 用 dir() 发现、getattr() 分派，返回 (helper, args) 形状，
# 同样没有 if-elif 链、没有第二份支持清单。
import vjs_util, vjs_meta

# 事件名后缀类修饰符（Vue 官方 onClickCapture / onClickOnce / onKeyupPassive）
SUFFIX = {"capture": "Capture", "once": "Once", "passive": "Passive"}
# runtime 的 parseName 按 Once -> Capture -> Passive 顺序剥离，组合必须按这个顺序拼
SUFFIX_ORDER = ["once", "capture", "passive"]

class ModifierTable:
    """每个 mod_<name> 是一个修饰符的协议翻译"""

    def mod_stop(self): return {"withModifiers": "stop"}
    def mod_prevent(self): return {"withModifiers": "prevent"}
    def mod_self(self): return {"withModifiers": "self"}
    def mod_ctrl(self): return {"withModifiers": "ctrl"}
    def mod_shift(self): return {"withModifiers": "shift"}
    def mod_alt(self): return {"withModifiers": "alt"}
    def mod_meta(self): return {"withModifiers": "meta"}
    def mod_exact(self): return {"withModifiers": "exact"}
    def mod_left(self): return {"withModifiers": "left"}
    def mod_right(self): return {"withModifiers": "right"}
    def mod_middle(self): return {"withModifiers": "middle"}
    def mod_enter(self): return {"withKeys": "enter"}
    def mod_tab(self): return {"withKeys": "tab"}
    def mod_delete(self): return {"withKeys": "delete"}
    def mod_esc(self): return {"withKeys": "esc"}
    def mod_space(self): return {"withKeys": "space"}
    def mod_up(self): return {"withKeys": "up"}
    def mod_down(self): return {"withKeys": "down"}
    def mod_left_key(self): return {"withKeys": "left"}
    def mod_right_key(self): return {"withKeys": "right"}

    def describe(self):
        return "ModifierTable: 每个 mod_<name> 是一个修饰符"

class ModRegistry:
    def __init__(self, private table):
        self.names = []
        self.scan()

    def scan(self):
        for n in dir(self.table):
            if n.startswith("mod_"):
                self.names.append(n[4:])
        self.names.sort()

    def supported(self):
        return self.names

    def apply(self, mods):
        wm = []
        wk = []
        suffix = ""
        seen_suffix = []
        for m in mods:
            if m in SUFFIX:
                seen_suffix.append(m)
                continue
            name = m.replace("-", "_")
            # "left"/"right" 作为按键时与鼠标键同名，约定加 _key 后缀区分
            if not hasattr(self.table, "mod_" + name):
                vjs_util.die("vjs: 不支持的修饰符 '" + m + "'，可用: " + ", ".join(self.names))
            fn = getattr(self.table, "mod_" + name)
            r = fn()
            match r:
                case {"withModifiers": a}: wm.append(vjs_util.js_quote(a))
                case {"withKeys": a}: wk.append(vjs_util.js_quote(a))
                case _: pass
        for m in SUFFIX_ORDER:
            if m in seen_suffix: suffix = suffix + SUFFIX[m]
        return {"wm": wm, "wk": wk, "suffix": suffix}

    def describe(self):
        return "修饰符表（dir 自动发现）: " + ", ".join(self.names)

def make_registry():
    return ModRegistry(ModifierTable())
