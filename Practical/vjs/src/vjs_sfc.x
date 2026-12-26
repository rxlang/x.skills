# vjs_sfc.x — .vue 段切分与 <script> / <script setup> 分析
# 支持 SFC src imports（<script src>/<template src>/<style src>）与 Custom Blocks。
# 宏展开走第三张反射表；普通 <script> 与 setup 并存按官方 compileScript 形态合并。
import os, re, hashlib, vjs_util

def dir_of(p):
    d = re.sub(r"/?[^/]*$", "", p)
    if d == "": return "."
    return d

def attr_map(s):
    d = {}
    for k, v in re.findall(r"([^\s=/>]+)(?:=\"([^\"]*)\")?", s):
        if k != "/": d[k] = v
    return d

def block_body(attrs, body, base_dir, label):
    """src= 时从相对 .vue 所在目录读外部文件；内联与 src 互斥（官方 SFC 规则）"""
    content = body.strip()
    if "src" in attrs and attrs["src"] != "":
        if content != "": vjs_util.die("vjs: " + label + " 不能同时有内联内容和 src=")
        return vjs_util.read_text(os.path.join(base_dir, attrs["src"])).strip()
    return content

def check_lang(attrs, tag):
    if "lang" not in attrs or attrs["lang"] == "": return
    lang = attrs["lang"]
    if tag == "script" and lang != "js":
        vjs_util.die("vjs: 不支持 TS / lang=" + lang + "，只认标准 JS 的 <script>")
    if tag == "template" and lang != "html":
        vjs_util.die("vjs: 不支持 <template lang=" + lang + ">")
    if tag == "style" and lang != "css":
        vjs_util.die("vjs: 不支持 <style lang=" + lang + ">")

def custom_ext(attrs, src):
    if "lang" in attrs and attrs["lang"] != "": return attrs["lang"]
    if src != "":
        ext = os.path.splitext(src)[1]
        if ext != "": return ext[1:]
    return "txt"

def take_one(rest, tag):
    """取该 tag 的所有闭合块，并把它们从顶层文本里摘掉（避免内部标签污染 custom 扫描）"""
    pat = r"<" + tag + r"([^>]*)>([\s\S]*?)</" + tag + r"\s*>"
    found = re.findall(pat, rest)
    return found, re.sub(pat, "", rest)

def take_template(rest):
    """<template> 内可以嵌 <template #slot>，必须按深度配对，不能用非贪婪正则。
    收口层后 match.start()/end() 与字符串切片同为码点语义，直接按偏移配对、切片。"""
    pat = r"<template([^>]*)>|</template\s*>"
    toks = []
    for m in re.finditer(pat, rest):
        toks.append({"text": m.group(0),
                     "attrs": m.group(1) if m.group(1) != None else "",
                     "start": m.start(), "end": m.end()})
    if len(toks) == 0: return None, rest
    open_i = -1
    for i in range(len(toks)):
        if toks[i]["text"].startswith("</"): continue
        if "#" in toks[i]["attrs"] or "v-slot" in toks[i]["attrs"]: continue
        open_i = i
        break
    if open_i < 0: return None, rest
    close_i = -1
    depth = 1
    for i in range(open_i + 1, len(toks)):
        if toks[i]["text"].startswith("</"): depth = depth - 1
        else: depth = depth + 1
        if depth == 0:
            close_i = i
            break
    if close_i < 0: vjs_util.die("vjs: <template> 未闭合")
    body = rest[toks[open_i]["end"]:toks[close_i]["start"]]
    remnant = rest[:toks[open_i]["start"]] + rest[toks[close_i]["end"]:]
    return (toks[open_i]["attrs"], body), remnant

def parse(src_path):
    src = vjs_util.read_text(src_path)
    src = re.sub(r"<!--[\s\S]*?-->", "", src)
    base_dir = dir_of(src_path)
    setup = ""
    normal = ""
    tpl = ""
    styles = []
    customs = []

    scripts, rest = take_one(src, "script")
    for attrs_s, body in scripts:
        a = attr_map(attrs_s)
        check_lang(a, "script")
        c = block_body(a, body, base_dir, "<script>")
        if "setup" in a: setup = c
        else: normal = c
    tmpl_block, rest = take_template(rest)
    if tmpl_block != None:
        a = attr_map(tmpl_block[0])
        check_lang(a, "template")
        tpl = block_body(a, tmpl_block[1], base_dir, "<template>")
    style_blocks, rest = take_one(rest, "style")
    for attrs_s, body in style_blocks:
        a = attr_map(attrs_s)
        check_lang(a, "style")
        styles.append({"scoped": "scoped" in a,
                       "css": block_body(a, body, base_dir, "<style>")})

    # 剩下的顶层文本只可能是 Custom Blocks：先摘自闭合（避免它跨过后面的闭合标签）
    self_pat = r"<([a-zA-Z][\w-]*)([^>]*)/>"
    for tag, attrs_s in re.findall(self_pat, rest):
        if tag in ["script", "template", "style"]: continue
        a = attr_map(attrs_s)
        s = a.get("src") ?? ""
        customs.append({"tag": tag, "lang": a.get("lang") ?? "",
                        "src": s, "ext": custom_ext(a, s),
                        "content": block_body(a, "", base_dir, "<" + tag + "/>")})
    rest = re.sub(self_pat, "", rest)
    custom_pat = r"<([a-zA-Z][\w-]*)([^>]*)>([\s\S]*?)</([a-zA-Z][\w-]*)\s*>"
    for tag, attrs_s, body, close in re.findall(custom_pat, rest):
        if tag != close or tag in ["script", "template", "style"]: continue
        a = attr_map(attrs_s)
        s = a.get("src") ?? ""
        customs.append({"tag": tag, "lang": a.get("lang") ?? "",
                        "src": s, "ext": custom_ext(a, s),
                        "content": block_body(a, body, base_dir, "<" + tag + ">")})

    # 纯 Vue SFC 可以只有普通 <script>（Options API），不必有 <script setup>
    if setup == "" and normal.strip() == "":
        vjs_util.die("vjs: " + src_path + " 缺 <script> / <script setup>")
    if tpl == "": vjs_util.die("vjs: " + src_path + " 缺 <template>")
    name = vjs_util.stem(src_path)
    sid = "data-v-" + hashlib.sha256(name + ":" + src).hexdigest()[:8]
    scoped = False
    for b in styles:
        if b["scoped"]: scoped = True
    return {"name": name, "dir": base_dir, "src": src, "setup": setup,
            "normal": normal, "template": tpl, "styles": styles,
            "customs": customs, "scoped": scoped, "sid": sid}

def describe(src_path):
    d = parse(src_path)
    script_kind = "none"
    if d["setup"] != "": script_kind = "setup"
    elif d["normal"] != "": script_kind = "options"
    lines = ["SFC " + d["name"] + " (" + src_path + ")",
             "  script: " + script_kind +
             "  template: yes  styles: " + str(len(d["styles"])) +
             "  scopeId: " + d["sid"],
             "  custom blocks: " + str(len(d["customs"]))]
    for b in d["customs"]:
        origin = "src=" + b["src"] if b["src"] != "" else "inline"
        lines.append("    <" + b["tag"] + "> -> " + d["name"] + "." + b["tag"] + "." + b["ext"] +
                     "  (" + origin + ", " + str(len(b["content"])) + " bytes)")
    return "\n".join(lines)

# 普通 <script>：export default 的对象字面量字段并入 __sfc__，其余留在模块顶层
def analyze_normal(normal):
    if normal.strip() == "": return {"head": "", "default": ""}
    m = re.search(r"export\s+default\s*\{([\s\S]*)\}", normal)
    if not m: return {"head": normal.strip(), "default": ""}
    rest = normal[:m.start()] + normal[m.end():]
    lines = [l.strip() for l in rest.split("\n") if l.strip() != ""]
    return {"head": "\n".join(lines), "default": m.group(1).strip()}

# match/case 分派行类别，比 if-elif 链顺手
def classify(line):
    m = re.search(r"^(?:(?:const|let|var)\s+([A-Za-z_$][\w$]*)\s*=\s*)?define([A-Z][\w$]*)\s*\((.*)\)", line)
    if m:
        cap = m.group(2)
        assign = m.group(1)
        if assign == None: assign = ""
        return {"kind": "macro", "name": cap[0].lower() + cap[1:],
                "arg": m.group(3).strip(), "assign": assign}
    m = re.search(r"^(?:const|let|var)\s+([A-Za-z_$][\w$]*)", line)
    if m: return {"kind": "decl", "name": m.group(1)}
    m = re.search(r"^(?:function|class)\s+([A-Za-z_$][\w$]*)", line)
    if m: return {"kind": "decl", "name": m.group(1)}
    if line.startswith("import "): return {"kind": "import"}
    return {"kind": "stmt"}

def analyze_setup(setup, macros):
    imports = []
    body = []
    binds = []
    extra_imports = []
    models = []
    fields = {"props": None, "emits": None, "options": None, "expose": None}
    for raw in setup.split("\n"):
        line = raw.strip()
        if line == "": continue
        # 只有顶格声明才是 setup 顶层绑定；缩进的是函数体/块内语句，原样搬运但不进 __returned__
        top = not (raw.startswith(" ") or raw.startswith("\t"))
        c = classify(line)
        match c:
            case {"kind": "macro", "name": n, "arg": arg, "assign": a}:
                r = macros.expand(n, arg)
                f = r["field"]
                v = r["value"]
                match f:
                    case "props":
                        fields["props"] = v
                        if a != "":
                            body.append("const " + a + " = __props;")
                            binds.append(a)
                    case "emits":
                        fields["emits"] = v
                        if a != "":
                            body.append("const " + a + " = __emit;")
                            binds.append(a)
                    case "options":
                        fields["options"] = v
                    case "expose":
                        fields["expose"] = v
                    case "model":
                        # defineModel -> props/emits + useModel(__props, ...) 绑定
                        mname = "modelValue"
                        opts = v
                        if v != "" and (v.startswith("'") or v.startswith("\"")):
                            mname = v[1:len(v) - 1]
                            opts = ""
                        models.append({"name": mname, "var": a, "opts": opts})
                        if a != "":
                            call = "_useModel(__props, " + vjs_util.js_quote(mname)
                            if opts != "": call = call + ", " + opts
                            call = call + ")"
                            body.append("const " + a + " = " + call)
                            binds.append(a)
                            extra_imports.append("import { useModel as _useModel } from \"vue\"")
            case {"kind": "import"}:
                imports.append(line)
            case {"kind": "decl", "name": n}:
                body.append(line)
                if top: binds.append(n)
            case _:
                body.append(line)
    if len(models) > 0 and fields["props"] == None:
        ps = [vjs_util.js_quote(m["name"]) + ": {}" for m in models]
        fields["props"] = "{ " + ", ".join(ps) + " }"
    if len(models) > 0 and fields["emits"] == None:
        es = [vjs_util.js_quote("update:" + m["name"]) for m in models]
        fields["emits"] = "[" + ", ".join(es) + "]"
    return {"imports": imports, "extra_imports": extra_imports,
            "body": body, "binds": binds,
            "fields": fields, "needs_emit": fields["emits"] != None,
            "has_setup": setup.strip() != ""}
