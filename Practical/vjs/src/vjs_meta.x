# vjs_meta.x — Vue 3 编译协议常量（完整协议，不自己发明暗号）
# constexpr / type 别名：编译期展开的位标志，运行时仍是普通 int。
import vjs_util

constexpr PATCH_TEXT = 1
constexpr PATCH_PROPS = 8
constexpr PATCH_FULL_PROPS = 16
constexpr PATCH_STABLE_FRAGMENT = 64
constexpr PATCH_UNKEYED_FRAGMENT = 256
constexpr PATCH_BAIL = -2
type Flag = int

# 官方 runtime helper 名（编译产物 import 它们，浏览器自己加载）
HELPERS = {
    "openBlock": "_openBlock",
    "createElementBlock": "_createElementBlock",
    "createElementVNode": "_createElementVNode",
    "createCommentVNode": "_createCommentVNode",
    "toDisplayString": "_toDisplayString",
    "renderList": "_renderList",
    "Fragment": "_Fragment",
    "withDirectives": "_withDirectives",
    "vModelText": "_vModelText",
    "vModelCheckbox": "_vModelCheckbox",
    "vModelRadio": "_vModelRadio",
    "vModelSelect": "_vModelSelect",
    "toHandlers": "_toHandlers",
    "vShow": "_vShow",
    "withModifiers": "_withModifiers",
    "withKeys": "_withKeys",
    "setBlockTracking": "_setBlockTracking",
    "withMemo": "_withMemo",
    "toHandlerKey": "_toHandlerKey",
    "defineComponent": "_defineComponent",
    "mergeProps": "_mergeProps",
    "guardReactiveProps": "_guardReactiveProps",
    "normalizeClass": "_normalizeClass",
    "normalizeStyle": "_normalizeStyle",
    "createVNode": "_createVNode",
    "renderSlot": "_renderSlot",
    "withCtx": "_withCtx",
    "resolveDynamicComponent": "_resolveDynamicComponent",
    "createTextVNode": "_createTextVNode",
    "useModel": "_useModel",
    "vModelDynamic": "_vModelDynamic",
}

def helper(name):
    if name not in HELPERS: vjs_util.die("vjs: 未知 helper " + name)
    return HELPERS[name]

# switch/case 分派 bitmask -> 官方注释形状（组合值按位合成）
def flag_comment(v: Flag) -> str:
    if v == 0: return "0"
    if v == PATCH_BAIL: return "-2 /* BAIL */"
    names = []
    if v & PATCH_TEXT: names.append("TEXT")
    if v & PATCH_PROPS: names.append("PROPS")
    if v & PATCH_FULL_PROPS: names.append("FULL_PROPS")
    if v & PATCH_STABLE_FRAGMENT: names.append("STABLE_FRAGMENT")
    if v & PATCH_UNKEYED_FRAGMENT: names.append("UNKEYED_FRAGMENT")
    if len(names) == 0: return str(v)
    return str(v) + " /* " + ", ".join(names) + " */"

def combine(a: Flag, b: Flag) -> Flag:
    return a | b

def helper_import(used):
    names = []
    for k in HELPERS:
        if k in used: names.append(k + " as " + HELPERS[k])
    if len(names) == 0: return ""
    return "import { " + ", ".join(names) + " } from \"vue\"\n"

def use(ctx, name):
    if name not in ctx["helpers"]: ctx["helpers"].append(name)
    return helper(name)

def mark_structural(ctx):
    # 结构会变的子树：让父按官方协议带 BAIL，runtime 走完整 diff
    ctx["struct_count"] = ctx["struct_count"] + 1

def alloc_cache(ctx):
    # 一直留着的 _cache 形参：v-once / v-memo 才真正往里写
    i = ctx["cache_index"]
    ctx["cache_index"] = i + 1
    return i
