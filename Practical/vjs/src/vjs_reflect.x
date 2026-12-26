# vjs_reflect.x — 反射驱动的指令注册表
#
# 核心：新增一条 Vue 指令 = 在 DirectiveTable 上加一个 on_<name> 方法。
# Registry.scan() 用 dir() 自动发现，dispatch() 用 getattr() 动态分派，
# 没有 if-elif 链，也没有第二份「支持哪些指令」的清单。
import vjs_util, vjs_meta, vjs_mods, vjs_macro

def ident_char(c):
    return ("a" <= c and c <= "z") or ("A" <= c and c <= "Z") or \
           ("0" <= c and c <= "9") or c == "_" or c == "$"

def ident_start(c):
    return ("a" <= c and c <= "z") or ("A" <= c and c <= "Z") or c == "_" or c == "$"

# 复合表达式里的裸标识符要挂到 _ctx. 上；字面量、关键字、属性名、对象键不动。
# 让 :class="{ day: theme == 'day' }"、v-show="count > 0"、@click="setTheme('day')"
# 这类地道 Vue 写法不用为了迁就编译器改写法。
KEYWORDS = ["true", "false", "null", "undefined", "this", "typeof", "instanceof",
            "in", "of", "new", "return", "void", "delete", "await", "async",
            "function", "class", "let", "const", "var", "if", "else", "for",
            "while", "do", "switch", "case", "default", "break", "continue",
            "try", "catch", "finally", "throw", "yield", "Math", "JSON",
            "Object", "Array", "String", "Number", "Boolean", "Date", "RegExp",
            "parseInt", "parseFloat", "isNaN", "NaN", "Infinity", "console"]

def prefix_expr(s, ctx):
    ls = ctx.get("locals") ?? []
    out = ""
    i = 0
    n = len(s)
    while i < n:
        c = s[i]
        if c == "'" or c == "\"" or c == "`":
            q = c
            j = i + 1
            while j < n:
                if s[j] == "\\": j = j + 2; continue
                if s[j] == q: j = j + 1; break
                j = j + 1
            out = out + s[i:j]
            i = j
            continue
        if ident_start(c):
            j = i
            while j < n and ident_char(s[j]): j = j + 1
            w = s[i:j]
            prev = ""
            k = i - 1
            while k >= 0 and s[k] == " ": k = k - 1
            if k >= 0: prev = s[k]
            nxt = ""
            m = j
            while m < n and s[m] == " ": m = m + 1
            if m < n: nxt = s[m]
            if w in KEYWORDS or prev == "." or nxt == ":" or w in ls:
                out = out + w
            else:
                out = out + "_ctx." + w
            i = j
            continue
        out = out + c
        i = i + 1
    return out

def camelize(s):
    """v-bind 的 .camel 修饰符：foo-bar -> fooBar（官方 camelize 语义）"""
    out = ""
    up = False
    for c in s:
        if c == "-":
            up = True
            continue
        if up:
            out = out + c.upper()
            up = False
        else:
            out = out + c
    return out

def bind_mods(prop, mods):
    """官方 v-bind 修饰符：.camel 转驼峰，.prop 用 '.' 前缀，.attr 用 '^' 前缀"""
    if "prop" in mods and "attr" in mods:
        vjs_util.die("vjs: .prop 与 .attr 不能同时使用")
    for m in mods:
        if m not in ["camel", "prop", "attr"]:
            vjs_util.die("vjs: 不支持的 v-bind 修饰符 '" + m + "'，可用: camel, prop, attr")
    if "camel" in mods: prop = camelize(prop)
    if "prop" in mods: prop = "." + prop
    if "attr" in mods: prop = "^" + prop
    return prop

def simple_ident(s):
    if s == "" or not ident_start(s[0]): return False
    for c in s[1:]:
        if not ident_char(c): return False
    return True

def scope_expr(val, ctx):
    """把模板表达式放到正确的作用域：v-for 局部变量不加 _ctx. 前缀。
    支持 local / local.prop / local == 'x' 这类整体表达式；
    'blocks.length' 不会被名为 'b' 的 local 误匹配。"""
    ls = ctx.get("locals") ?? []
    for l in ls:
        if val == l: return val
        if val.startswith(l) and len(val) > len(l):
            c = val[len(l)]
            if c == "." or not ident_char(c): return val
    return prefix_expr(val, ctx)

class DirectiveTable:
    """每个 on_<name> 是一条指令的编译处理器"""

    def on_bind(self, node, ctx):
        # :prop="expr" / v-bind:prop="expr" / :[prop]="expr" / v-bind="obj"
        key = node["key"]
        val = node["val"]
        if key == "":
            # 无参 v-bind：官方协议走 mergeProps + guardReactiveProps
            return {"spread": True, "expr": scope_expr(val, ctx)}
        prop = bind_mods(key, node.get("mods") ?? [])
        e = scope_expr(val, ctx)
        if "dynamic_key" in node:
            return {"dynamic": True, "key": "[" + scope_expr(prop, ctx) + "]",
                    "expr": e, "dyn_key": True}
        if prop == "class": e = vjs_meta.use(ctx, "normalizeClass") + "(" + e + ")"
        elif prop == "style": e = vjs_meta.use(ctx, "normalizeStyle") + "(" + e + ")"
        return {"dynamic": True, "key": prop, "expr": e}

    def on_on(self, node, ctx):
        # @click="fn" / v-on:click="fn" / @click.stop.prevent / @[event].enter
        # v-on="obj" 对象语法：官方走 toHandlers + mergeProps，动态键
        ev = node["key"]
        if ev == "":
            vjs_meta.use(ctx, "toHandlers")
            return {"raw_spread": True,
                    "expr": vjs_meta.helper("toHandlers") + "(" + scope_expr(node["val"], ctx) + ")"}
        suffix = ""
        expr = scope_expr(node["val"], ctx)
        # @click="setTheme('day')" 是内联语句，不是函数引用：包成 handler
        if not simple_ident(node["val"]): expr = "() => " + expr
        if "mods" in node and len(node["mods"]) > 0:
            r = ctx["mods"].apply(node["mods"])
            suffix = r["suffix"]
            if len(r["wk"]) > 0:
                vjs_meta.use(ctx, "withKeys")
                expr = vjs_meta.helper("withKeys") + "(" + expr + ", [" + ", ".join(r["wk"]) + "])"
            if len(r["wm"]) > 0:
                vjs_meta.use(ctx, "withModifiers")
                expr = vjs_meta.helper("withModifiers") + "(" + expr + ", [" + ", ".join(r["wm"]) + "])"
        if "dynamic_key" in node:
            vjs_meta.use(ctx, "toHandlerKey")
            key = "[" + vjs_meta.helper("toHandlerKey") + "(" + scope_expr(ev, ctx) + ")]"
            return {"dynamic": True, "key": key, "expr": expr, "dyn_key": True}
        pname = "on" + ev[0].upper() + ev[1:] + suffix
        return {"dynamic": True, "key": pname, "expr": expr}

    def on_if(self, node, ctx):
        return {"control": "if", "expr": scope_expr(node["val"], ctx)}

    def on_elseif(self, node, ctx):
        return {"control": "elseif", "expr": scope_expr(node["val"], ctx)}

    def on_else(self, node, ctx):
        return {"control": "else"}

    def on_for(self, node, ctx):
        # "item in items" / "item of items" / "(v, k, i) in obj"
        # local 是回调签名，locals 是作用域变量名表
        v = node["val"]
        sep = ""
        if " in " in v: sep = " in "
        elif " of " in v: sep = " of "
        if sep != "":
            left = v.split(sep, 1)[0].strip().strip("()").strip()
            right = v.split(sep, 1)[1].strip()
        else:
            left = "item"
            right = v
        names = [x.strip() for x in left.split(",") if x.strip() != ""]
        return {"control": "for", "expr": scope_expr(right, ctx),
                "local": ", ".join(names), "locals": names}

    def on_model(self, node, ctx):
        ms = node.get("mods") ?? []
        arg = node.get("key") ?? "modelValue"
        if arg == "": arg = "modelValue"
        return {"model": scope_expr(node["val"], ctx), "model_mods": ms,
                "model_arg": arg}

    def on_show(self, node, ctx):
        return {"show": scope_expr(node["val"], ctx)}

    def on_html(self, node, ctx):
        return {"html": scope_expr(node["val"], ctx)}

    def on_text(self, node, ctx):
        return {"text": scope_expr(node["val"], ctx)}

    def on_pre(self, node, ctx):
        return {"ignore": True}

    def on_cloak(self, node, ctx):
        return {"ignore": True}

    def on_slot(self, node, ctx):
        # <template v-slot:name> / <template #name>
        n = node["key"]
        if n == "" or n == "default": n = "default"
        return {"slot": n}

    def on_once(self, node, ctx):
        return {"cache": "once"}

    def on_memo(self, node, ctx):
        deps = [d.strip() for d in node["val"].strip("[]").split(",") if d.strip() != ""]
        return {"cache": "memo", "deps": [scope_expr(d, ctx) for d in deps]}

    def describe(self):
        return "DirectiveTable: 每个 on_<name> 是一条指令"

class Registry:
    """参数属性 + 反射发现，registry 本身不写死任何指令名"""

    def __init__(self, private table):
        self.names = []
        self.mods = vjs_mods.make_registry()
        self.macros = vjs_macro.make_registry()
        self.scan()

    def scan(self):
        for n in dir(self.table):
            if n.startswith("on_"):
                self.names.append(n[3:])
        self.names.sort()

    def has(self, name):
        return hasattr(self.table, "on_" + name)

    def dispatch(self, name, node, ctx):
        key = name.replace("-", "")
        if not self.has(key):
            vjs_util.die("vjs: 不支持的指令 '" + name + "'，可用: " + ", ".join(self.names))
        fn = getattr(self.table, "on_" + key)
        return fn(node, ctx)

    def supported(self):
        return self.names

    def describe(self):
        lines = []
        for n in self.names:
            fn = getattr(self.table, "on_" + n)
            lines.append("  " + n + " -> " + fn.__name__)
        return "指令表（dir 自动发现）:\n" + "\n".join(lines)

def make_registry():
    return Registry(DirectiveTable())
