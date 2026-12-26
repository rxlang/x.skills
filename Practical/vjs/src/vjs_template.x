# vjs_template.x — 模板 -> 节点树 -> Vue 3 render 串
# 栈式解析产 dict 节点，match/case 分派；指令与修饰符都由反射注册表动态分派。
import re, vjs_util, vjs_meta, vjs_reflect

# 标签内属性值允许出现 >（如 v-show="count > 0"）：引号内的 > 不截断标签
TAG_INNER = r"(?:[^>\"']|\"[^\"]*\"|'[^']*')*"
TOKEN = r"<!--[\s\S]*?-->|</[a-zA-Z][\w-]*\s*>|<[a-zA-Z][\w-]*" + TAG_INNER + r">|[^<]+"
OPEN_TAG = r"^<([a-zA-Z][\w-]*)(" + TAG_INNER + r")>$"
VOID_TAGS = ["input", "br", "hr", "img", "meta", "link", "area",
             "base", "col", "embed", "source", "track", "wbr"]

def tokenize(tpl):
    return [t for t in re.findall(TOKEN, tpl) if t.strip() != "" and not t.startswith("<!--")]

def parse_attrs(s):
    out = []
    for k, v in re.findall(r"([^\s=/>]+)(?:=\"([^\"]*)\")?", s):
        if k == "/" or k == "": continue
        if v == "": v = ""
        # 拆 .modifier 后缀
        mods = []
        if "." in k:
            bits = k.split(".")
            k = bits[0]
            mods = bits[1:]
        # 插槽语法：#name / v-slot / v-slot:name
        if k.startswith("#") or k == "v-slot" or k.startswith("v-slot:"):
            sname = "default"
            if ":" in k: sname = k.split(":", 1)[1]
            elif k.startswith("#") and len(k) > 1: sname = k[1:]
            out.append({"dir": "slot", "key": sname, "val": v})
            continue
        dyn_key = False
        key = k
        if k.startswith(":") or k.startswith("@") or k.startswith("v-"):
            base = k[1:] if not k.startswith("v-") else k[2:]
            if ":" in base: key = base.split(":", 1)[1]
            else: key = base if k.startswith(":") or k.startswith("@") else ""
            if key.startswith("[") and key.endswith("]"):
                key = key[1:-1]
                dyn_key = True
        if k.startswith(":"):
            a = {"dir": "bind", "key": key, "val": v}
        elif k.startswith("@"):
            a = {"dir": "on", "key": key, "val": v}
        elif k.startswith("v-"):
            a = {"dir": k[2:] if ":" not in k[2:] else k[2:].split(":", 1)[0],
                 "key": key, "val": v}
        else:
            a = {"dir": "static", "key": k, "val": v}
        if dyn_key: a["dynamic_key"] = True
        if len(mods) > 0: a["mods"] = mods
        out.append(a)
    return out

def parse_tree(tpl):
    root = {"kind": "root", "children": []}
    stack = [root]
    for t in tokenize(tpl):
        m = re.search(OPEN_TAG, t)
        if m:
            node = {"kind": "tag", "tag": m.group(1),
                    "attrs": parse_attrs(m.group(2).strip()),
                    "children": [], "self": m.group(2).strip().endswith("/")}
            stack[-1]["children"].append(node)
            if not node["self"] and node["tag"] not in VOID_TAGS: stack.append(node)
            continue
        if re.search(r"^</[a-zA-Z][\w-]*\s*>$", t):
            if len(stack) > 1: stack.pop()
            continue
        txt = t.strip()
        if txt != "": stack[-1]["children"].append({"kind": "text", "text": txt})
    return root

# ---- 文本：静态片段 + {{ }} 插值 -> 官方 _toDisplayString 串 ----
def compile_text(txt, ctx):
    exprs = re.findall(r"\{\{\s*([^}]+?)\s*\}\}", txt)
    if len(exprs) == 0: return vjs_util.js_quote(txt), False
    vjs_meta.use(ctx, "toDisplayString")
    masked = re.sub(r"\{\{\s*[^}]+?\s*\}\}", "@@VJS@@", txt)
    chunks = masked.split("@@VJS@@")
    pieces = []
    for i in range(len(exprs)):
        if chunks[i] != "": pieces.append(vjs_util.js_quote(chunks[i]))
        ex = exprs[i]
        base = vjs_reflect.scope_expr(ex, ctx)
        pieces.append("_toDisplayString(" + base + ")")
    tail = chunks[len(exprs)]
    if tail != "": pieces.append(vjs_util.js_quote(tail))
    return " + ".join(pieces), True

# ---- 指令分派：所有属性过一遍反射注册表 ----
def collect(node, ctx, reg):
    info = {"props": [], "dynamic": [], "spreads": [], "raw_spreads": [],
            "static_special": {}, "control": None,
            "model": None, "html": None, "show": None, "ctrl_expr": None,
            "local": None, "locals": [], "dyn_key": False, "cache": None,
            "cache_deps": [], "slot": None, "slot_props": None,
            "text": None, "model_mods": [], "model_arg": "modelValue"}
    for a in node["attrs"]:
        d = a["dir"]
        match d:
            case "static":
                k = a["key"] if re.search(r"^[A-Za-z_$][\w$]*$", a["key"]) else vjs_util.js_quote(a["key"])
                if k == "class" or k == "style":
                    info["static_special"][k] = vjs_util.js_quote(a["val"])
                else:
                    info["props"].append(k + ": " + vjs_util.js_quote(a["val"]))
            case _:
                r = reg.dispatch(d, a, ctx)
                match r:
                    case {"spread": True, "expr": e}:
                        info["spreads"].append(e)
                        info["dyn_key"] = True
                    case {"raw_spread": True, "expr": e}:
                        info["raw_spreads"].append(e)
                        info["dyn_key"] = True
                    case {"dynamic": True, "key": k, "expr": e, "dyn_key": True}:
                        info["props"].append(k + ": " + e)
                        info["dyn_key"] = True
                    case {"dynamic": True, "key": k, "expr": e}:
                        if k in info["static_special"]:
                            # 官方 compile 形态：静态与动态同名 class/style 合并成 normalizeXxx([...])
                            fn = vjs_meta.helper("normalizeClass" if k == "class" else "normalizeStyle")
                            e = fn + "([" + info["static_special"][k] + ", " + e + "])"
                            del info["static_special"][k]
                        kk = k if re.search(r"^[A-Za-z_$][\w$]*$", k) else vjs_util.js_quote(k)
                        info["props"].append(kk + ": " + e)
                        if k != "key": info["dynamic"].append(vjs_util.js_quote(k))
                    case {"control": c, "expr": e, "local": l, "locals": ls}:
                        info["control"] = c
                        info["ctrl_expr"] = e
                        info["local"] = l
                        info["locals"] = ls
                    case {"control": c, "expr": e}:
                        info["control"] = c
                        info["ctrl_expr"] = e
                    case {"control": "else"}:
                        info["control"] = "else"
                    case {"model": e, "model_mods": ms, "model_arg": ma}:
                        info["model"] = e
                        info["model_mods"] = ms
                        info["model_arg"] = ma
                        key = "onUpdate:" + ma
                        info["props"].append(vjs_util.js_quote(key) + ": $event => ((" + e + ") = $event)")
                        info["dynamic"].append(vjs_util.js_quote(key))
                    case {"html": e}:
                        info["html"] = e
                    case {"text": e}:
                        info["text"] = e
                    case {"slot": s}:
                        info["slot"] = s
                        if "val" in a and a["val"].strip() != "":
                            info["slot_props"] = a["val"].strip()
                    case {"show": e}:
                        info["show"] = e
                    case {"cache": "once"}:
                        info["cache"] = "once"
                    case {"cache": "memo", "deps": ds}:
                        info["cache"] = "memo"
                        info["cache_deps"] = ds
                    case _:
                        pass
    for k in info["static_special"]:
        info["props"].append(k + ": " + info["static_special"][k])
    return info

def props_txt(info, ctx):
    obj = "null"
    if len(info["props"]) > 0:
        obj = "{ " + ", ".join(info["props"]) + " }"
    if len(info["spreads"]) == 0 and len(info["raw_spreads"]) == 0: return obj
    # 单个无参 v-on="obj" 且没有别的 props：官方直接把 toHandlers 结果当 props 对象
    if len(info["spreads"]) == 0 and len(info["raw_spreads"]) == 1 and obj == "null":
        return info["raw_spreads"][0]
    mp = vjs_meta.use(ctx, "mergeProps")
    args = []
    if len(info["spreads"]) > 0:
        gr = vjs_meta.use(ctx, "guardReactiveProps")
        for e in info["spreads"]:
            args.append(gr + "(" + e + ")")
    for e in info["raw_spreads"]:
        args.append(e)
    if obj != "null": args.append(obj)
    return mp + "(" + ", ".join(args) + ")"

def control_of(node, ctx, reg):
    if node["kind"] != "tag": return None
    return collect(node, ctx, reg)["control"]

# ---- 组件 / 插槽（模块图把 .vue import 改写后，模板里可直接用组件名） ----
def component_expr(node, ctx, reg):
    tag = node["tag"]
    if tag == "component":
        for a in node["attrs"]:
            if a["dir"] == "bind" and a["key"] == "is":
                e = vjs_reflect.scope_expr(a["val"], ctx)
                return "(" + vjs_meta.use(ctx, "resolveDynamicComponent") + "(" + e + "))"
        return None
    if tag in ctx["components"]: return tag
    return None

def as_children(k):
    if k.startswith("["): return k
    if k == "null": return "[]"
    return "[" + k + "]"

def slot_fn(kids, ctx):
    return vjs_meta.use(ctx, "withCtx") + "(() => " + as_children(kids) + ")"

def slot_param_names(params):
    """作用域插槽形参：{ item, i } / { item: it } / sp 都按标识符收成 local"""
    return re.findall(r"[A-Za-z_$][\w$]*", params)

def render_scope_slot(node, ctx, reg, params):
    # defer 保证形参 local 在函数退出时 LIFO 弹出，多个具名插槽互不串味
    names = slot_param_names(params)
    for n in names: ctx["locals"].append(n)
    for n in names:
        defer ctx["locals"].pop()
    kids, _ = children_txt(node, ctx, reg, False)
    return vjs_meta.use(ctx, "withCtx") + "((" + params + ") => " + as_children(kids) + ")"

def compile_slots(node, ctx, reg):
    named = []
    default_parts = []
    for c in node["children"]:
        if c["kind"] == "text":
            if c["text"].strip() == "": continue
            e, _ = compile_text(c["text"], ctx)
            default_parts.append(e)
            continue
        if c["tag"] == "template":
            info = collect(c, ctx, reg)
            if info["slot"] != None:
                named.append((info["slot"], c, info["slot_props"]))
                continue
        default_parts.append(compile_node(c, ctx, reg, False))
    parts = []
    for n, nd, params in named:
        fn = slot_fn(children_txt(nd, ctx, reg, False)[0], ctx) if params == None \
             else render_scope_slot(nd, ctx, reg, params)
        parts.append(vjs_util.js_quote(n) + ": " + fn)
    if len(default_parts) > 0:
        parts.append("default: " + slot_fn("[" + ", ".join(default_parts) + "]", ctx))
    parts.append("_: 1")
    return "{ " + ", ".join(parts) + " }"

def compile_component(node, ctx, reg, comp):
    vjs_meta.mark_structural(ctx)
    info = collect(node, ctx, reg)
    if info["model"] != None:
        e = info["model"]
        ma = info["model_arg"]
        upd = "onUpdate:" + ma
        info["props"] = [x for x in info["props"]
                         if not x.startswith(vjs_util.js_quote(upd))]
        info["dynamic"] = [x for x in info["dynamic"] if x != vjs_util.js_quote(upd)]
        prop_key = ma if re.search(r"^[A-Za-z_$][\w$]*$", ma) else vjs_util.js_quote(ma)
        info["props"].append(prop_key + ": " + e)
        info["props"].append(vjs_util.js_quote(upd) + ": $event => ((" + e + ") = $event)")
        if len(info["model_mods"]) > 0:
            mm = [vjs_util.js_quote(m) + ": true" for m in info["model_mods"]]
            info["props"].append(vjs_util.js_quote(ma + "Modifiers") + ": { " +
                                 ", ".join(mm) + " }")
        info["model"] = None
    if node["tag"] == "component":
        # :is 是组件身份，不是要透传的 prop
        info["props"] = [x for x in info["props"] if not x.startswith("is: ")]
    h = vjs_meta.use(ctx, "createVNode")
    expr = h + "(" + comp + ", " + props_txt(info, ctx) + ", " + compile_slots(node, ctx, reg) + ")"
    if info["show"] != None:
        vjs_meta.use(ctx, "vShow")
        wd = vjs_meta.use(ctx, "withDirectives")
        expr = wd + "(" + expr + ", [[" + vjs_meta.helper("vShow") + ", " + info["show"] + "]])"
    return expr

def compile_template_block(node, ctx, reg):
    """Vue 3 把 <template> 当透明包裹：产出 Fragment，不会渲染 <template> 元素。
    带 v-if / v-else / v-for 的 <template> 都走这里；:key 落到 Fragment 的 props。"""
    vjs_meta.mark_structural(ctx)
    info = collect(node, ctx, reg)
    # v-if/v-else 各分支都是 createElementBlock：dynamicChildren 为空，runtime 若把
    # 它们当同一 Fragment 复用会整棵跳过 diff。官方给每个分支不同 key 强制卸载重建。
    if info["control"] in ["if", "elseif", "else"] and \
       not any(p.startswith("key: ") for p in info["props"]):
        i = ctx.get("branch_index") ?? 0
        ctx["branch_index"] = i + 1
        info["props"].append("key: " + str(i))
    kids, _ = children_txt(node, ctx, reg, False)
    ob = vjs_meta.use(ctx, "openBlock")
    h = vjs_meta.use(ctx, "createElementBlock")
    f = vjs_meta.use(ctx, "Fragment")
    return "(" + ob + "(), " + h + "(" + f + ", " + props_txt(info, ctx) + ", " + \
           as_children(kids) + ", " + vjs_meta.flag_comment(vjs_meta.PATCH_STABLE_FRAGMENT) + "))"

def compile_one(node, ctx, reg, root):
    if node["tag"] == "template": return compile_template_block(node, ctx, reg)
    if node["tag"] == "slot": return compile_builtin_slot(node, ctx, reg)
    comp = component_expr(node, ctx, reg)
    if comp != None: return compile_component(node, ctx, reg, comp)
    return compile_element(node, ctx, reg, root)

def compile_builtin_slot(node, ctx, reg):
    vjs_meta.mark_structural(ctx)
    name = "default"
    attrs = []
    for a in node["attrs"]:
        if a["dir"] == "static" and a["key"] == "name":
            name = a["val"]
            continue
        attrs.append(a)
    # <slot :item="x" :i="idx"> 把属性编成 slot props 对象，交给消费端解构
    si = collect({"kind": "tag", "tag": "slot", "attrs": attrs, "children": []}, ctx, reg)
    sp = props_txt(si, ctx)
    vjs_meta.use(ctx, "renderSlot")
    kids, _ = children_txt(node, ctx, reg, False)
    expr = vjs_meta.helper("renderSlot") + "(_ctx.$slots, " + vjs_util.js_quote(name)
    if sp != "null" or kids != "null":
        expr = expr + ", " + (sp if sp != "null" else "{}")
    if kids != "null": expr = expr + ", () => " + as_children(kids)
    return expr + ")"

# ---- v-if / v-else-if / v-else 相邻兄弟合并成三元链（单文件内，不建模块图） ----
def compile_branch(kids, start, ctx, reg, root):
    vjs_meta.mark_structural(ctx)
    chain = []
    fallback = None
    i = start
    while i < len(kids):
        c = kids[i]
        if c["kind"] == "text" and c["text"].strip() == "":
            i = i + 1
            continue
        ctrl = control_of(c, ctx, reg)
        match ctrl:
            case "if":
                info = collect(c, ctx, reg)
                chain.append((info["ctrl_expr"], c))
            case "elseif":
                info = collect(c, ctx, reg)
                chain.append((info["ctrl_expr"], c))
            case "else":
                fallback = c
                i = i + 1
                break
            case _:
                break
        i = i + 1
    tail = "_createCommentVNode(\"v-if\", true)"
    if fallback != None:
        tail = compile_one(fallback, ctx, reg, root)
    else:
        vjs_meta.use(ctx, "createCommentVNode")
    j = len(chain) - 1
    while j >= 0:
        cond = chain[j][0]
        node = chain[j][1]
        yes = compile_one(node, ctx, reg, root)
        tail = "(" + cond + " ? " + yes + " : " + tail + ")"
        j = j - 1
    return tail, i

def children_txt(node, ctx, reg, root):
    kids = node["children"]
    if len(kids) == 0: return "null", False
    texts = []
    elems = []
    for c in kids:
        match c:
            case {"kind": "text"}: texts.append(c)
            case _: elems.append(c)
    if len(elems) == 0:
        if len(texts) == 1: return compile_text(texts[0]["text"], ctx)
        parts = []
        any_expr = False
        for t in texts:
            e, dyn = compile_text(t["text"], ctx)
            parts.append(e); any_expr = any_expr or dyn
        return " + ".join(parts), any_expr
    parts = []
    i = 0
    while i < len(kids):
        c = kids[i]
        if c["kind"] == "text":
            e, _ = compile_text(c["text"], ctx)
            parts.append(e)
            i = i + 1
            continue
        ctrl = control_of(c, ctx, reg)
        if ctrl == "if":
            expr, i = compile_branch(kids, i, ctx, reg, False)
            parts.append(expr)
        elif ctrl == "elseif" or ctrl == "else":
            vjs_util.die("vjs: v-else / v-else-if 必须紧跟 v-if 或 v-else-if 兄弟节点")
        else:
            parts.append(compile_node(c, ctx, reg, False))
            i = i + 1
    return "[" + ", ".join(parts) + "]", False

def model_helper(node, ctx):
    """官方 v-model 在原生元素上按控件类型选 runtime 指令（组件走 compile_component）"""
    tag = node["tag"]
    if tag == "select": return vjs_meta.use(ctx, "vModelSelect")
    if tag == "textarea": return vjs_meta.use(ctx, "vModelText")
    if tag != "input":
        vjs_util.die("vjs: v-model 只支持 input / textarea / select 与组件，不支持 <" + tag + ">")
    typ = ""
    dyn_type = False
    for a in node["attrs"]:
        if a["dir"] == "static" and a["key"] == "type": typ = a["val"]
        if a["dir"] == "bind" and a["key"] == "type": dyn_type = True
    if dyn_type: return vjs_meta.use(ctx, "vModelDynamic")
    if typ == "checkbox": return vjs_meta.use(ctx, "vModelCheckbox")
    if typ == "radio": return vjs_meta.use(ctx, "vModelRadio")
    return vjs_meta.use(ctx, "vModelText")

def compile_element(node, ctx, reg, root):
    info = collect(node, ctx, reg)
    before = ctx["struct_count"]
    kids, text_dyn = children_txt(node, ctx, reg, root)
    struct = ctx["struct_count"] > before
    flag = 0
    dyn_txt = ""
    if struct:
        # 官方协议：结构动态的子树带 BAIL，runtime 关掉 block 优化走完整 diff
        flag = vjs_meta.PATCH_BAIL
    else:
        if text_dyn: flag = vjs_meta.combine(flag, vjs_meta.PATCH_TEXT)
        # FULL_PROPS 与 PROPS 排他：动态参数名让 runtime 遍历整个 props
        if info["dyn_key"]:
            flag = vjs_meta.combine(flag, vjs_meta.PATCH_FULL_PROPS)
        elif len(info["dynamic"]) > 0:
            flag = vjs_meta.combine(flag, vjs_meta.PATCH_PROPS)
            dyn_txt = ", [" + ", ".join(info["dynamic"]) + "]"
    if info["html"] != None:
        info["props"].append("innerHTML: " + info["html"])
        kids = "null"
    if info["text"] != None:
        info["props"].append("textContent: " + info["text"])
        kids = "null"
    flag_txt = ""
    if flag != 0 or dyn_txt != "":
        flag_txt = ", " + vjs_meta.flag_comment(flag) + dyn_txt
    helper_name = "createElementBlock" if root else "createElementVNode"
    h = vjs_meta.use(ctx, helper_name)
    expr = h + "(" + vjs_util.js_quote(node["tag"]) + ", " + props_txt(info, ctx) + ", " + kids + flag_txt + ")"
    if info["model"] != None:
        if info["model_arg"] != "modelValue":
            vjs_util.die("vjs: v-model:" + info["model_arg"] + " 只支持组件，原生元素请用 v-model")
        mh = model_helper(node, ctx)
        wd = vjs_meta.use(ctx, "withDirectives")
        entry = "[" + mh + ", " + info["model"]
        if len(info["model_mods"]) > 0:
            mm = [vjs_util.js_quote(m) + ": true" for m in info["model_mods"]]
            entry = entry + ", void 0, { " + ", ".join(mm) + " }"
        entry = entry + "]"
        expr = wd + "(" + expr + ", [" + entry + "])"
    if info["show"] != None:
        vjs_meta.use(ctx, "vShow")
        wd = vjs_meta.use(ctx, "withDirectives")
        expr = wd + "(" + expr + ", [[" + vjs_meta.helper("vShow") + ", " + info["show"] + "]])"
    if info["cache"] == "once":
        vjs_meta.mark_structural(ctx)
        i = vjs_meta.alloc_cache(ctx)
        st = vjs_meta.use(ctx, "setBlockTracking")
        expr = "_cache[" + str(i) + "] || (" + st + "(-1), _cache[" + str(i) + "] = " + expr + ", " + st + "(1), _cache[" + str(i) + "])"
    elif info["cache"] == "memo":
        vjs_meta.mark_structural(ctx)
        i = vjs_meta.alloc_cache(ctx)
        wm = vjs_meta.use(ctx, "withMemo")
        deps = "[" + ", ".join(info["cache_deps"]) + "]"
        expr = wm + "(" + deps + ", () => " + expr + ", _cache, " + str(i) + ")"
    return expr

def compile_for(info, node, ctx, reg, root):
    vjs_meta.mark_structural(ctx)
    e = info["ctrl_expr"]
    if info["local"] == None: vjs_util.die("vjs: v-for 目前只认 'item in items'")
    left = info["local"]
    names = info["locals"]
    if len(names) == 0: names = [left]
    for n in names: ctx["locals"].append(n)
    for n in names:
        defer ctx["locals"].pop()
    vjs_meta.use(ctx, "renderList")
    vjs_meta.use(ctx, "Fragment")
    vjs_meta.use(ctx, "openBlock")
    vjs_meta.use(ctx, "createElementBlock")
    body = compile_one(node, ctx, reg, True)
    ob = vjs_meta.helper("openBlock")
    pref = "(" + ob + "(), "
    # <template v-for> 的 fragment 自带 openBlock，别再套一层
    if body.startswith(pref) and body.endswith(")"):
        body = body[len(pref):len(body) - 1]
    return "(" + ob + "(true), " + vjs_meta.helper("createElementBlock") + "(" + vjs_meta.helper("Fragment") + ", null, " + vjs_meta.helper("renderList") + "(" + e + ", (" + left + ") => { return (" + vjs_meta.helper("openBlock") + "(), " + body + ") }), " + vjs_meta.flag_comment(256) + "))"

def compile_node(node, ctx, reg, root):
    if node["kind"] == "root":
        kids = node["children"]
        real = [k for k in kids if k["kind"] == "tag"]
        if len(real) == 1 and len(kids) == 1:
            return compile_node(real[0], ctx, reg, True)
        vjs_meta.use(ctx, "Fragment")
        vjs_meta.use(ctx, "createElementBlock")
        parts = []
        i = 0
        while i < len(kids):
            k = kids[i]
            if k["kind"] == "text" and k["text"].strip() == "":
                i = i + 1
                continue
            if control_of(k, ctx, reg) == "if":
                expr, i = compile_branch(kids, i, ctx, reg, False)
                parts.append(expr)
            else:
                parts.append(compile_node(k, ctx, reg, False))
                i = i + 1
        ctx["is_fragment"] = True
        return "(" + vjs_meta.helper("openBlock") + "(), " + vjs_meta.helper("createElementBlock") + "(" + vjs_meta.helper("Fragment") + ", null, [" + ", ".join(parts) + "], 64 /* STABLE_FRAGMENT */))"
    if node["kind"] == "text":
        return compile_text(node["text"], ctx)[0]
    if node["tag"] == "slot":
        return compile_builtin_slot(node, ctx, reg)
    comp = component_expr(node, ctx, reg)
    if comp != None:
        return compile_component(node, ctx, reg, comp)
    info = collect(node, ctx, reg)
    if info["control"] == "for":
        return compile_for(info, node, ctx, reg, root)
    if info["control"] == "elseif" or info["control"] == "else":
        vjs_util.die("vjs: v-else / v-else-if 必须紧跟 v-if 或 v-else-if 兄弟节点")
    if info["control"] == "if":
        vjs_meta.use(ctx, "createCommentVNode")
        yes = compile_one(node, ctx, reg, root)
        return "(" + info["ctrl_expr"] + " ? " + yes + " : _createCommentVNode(\"v-if\", true))"
    return compile_one(node, ctx, reg, root)

def compile(tpl, reg, comps=None):
    if comps == None: comps = []
    ctx = {"helpers": [], "locals": [], "is_fragment": False,
           "cache_index": 0, "struct_count": 0, "mods": reg.mods,
           "components": comps}
    tree = parse_tree(tpl)
    expr = compile_node(tree, ctx, reg, True)
    if not ctx["is_fragment"]:
        vjs_meta.use(ctx, "openBlock")
        expr = "(" + vjs_meta.helper("openBlock") + "(), " + expr + ")"
    return {"render": expr, "helpers": ctx["helpers"],
            "cache_slots": ctx["cache_index"], "components": comps}
