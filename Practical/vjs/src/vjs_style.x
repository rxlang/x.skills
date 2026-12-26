# vjs_style.x — <style> 段 -> 一对一 CSS
# scoped 段逐段挂 [data-v-*]；全局段原样输出。多段仍只出一份 <name>.css。
import re, vjs_util

def protect_parens(sel):
    """把 :deep(.a .b) 括号内的空格换成占位符，避免被按空格切段"""
    out = ""
    i = 0
    while i < len(sel):
        hit = False
        for kw in [":deep(", ":global(", ":slotted("]:
            if sel[i:].startswith(kw):
                j = sel.find(")", i + len(kw))
                if j >= 0:
                    inner = sel[i + len(kw):j]
                    out = out + kw + inner.replace(" ", "\x00") + ")"
                    i = j + 1
                    hit = True
                    break
        if not hit:
            out = out + sel[i]
            i = i + 1
    return out

def scope_selector(sel, sid):
    parts = [p.strip() for p in sel.split(",") if p.strip() != ""]
    out = []
    for p in parts:
        segs = [x for x in protect_parens(p).split() if x != ""]
        scoped = []
        for seg in segs:
            # Vue scoped CSS 伪类：deep 不挂 scopeId，global 原样，slotted 给内部挂
            if seg.startswith(":deep(") and seg.endswith(")"):
                scoped.append(seg[6:len(seg) - 1].replace("\x00", " "))
                continue
            if seg.startswith(":global(") and seg.endswith(")"):
                scoped.append(seg[8:len(seg) - 1].replace("\x00", " "))
                continue
            if seg.startswith(":slotted(") and seg.endswith(")"):
                scoped.append(seg[9:len(seg) - 1].replace("\x00", " ") + "[" + sid + "]")
                continue
            if seg in [">", "+", "~"]:
                scoped.append(seg)
                continue
            m = re.search(r"^([^:\[]+)(.*)$", seg)
            if m: scoped.append(m.group(1) + "[" + sid + "]" + m.group(2))
            else: scoped.append(seg + "[" + sid + "]")
        out.append(" ".join(scoped))
    return ", ".join(out)

def rules(style):
    return re.findall(r"([^{}]+)\{([^{}]*)\}", style)

def compile_scoped(style, sid):
    lines = []
    for sel, body in rules(style):
        decl = vjs_util.clean_ws(body)
        if decl == "": continue
        lines.append(scope_selector(sel.strip(), sid) + " { " + decl + " }")
    if len(lines) == 0: return ""
    return "\n".join(lines) + "\n"

def compile_global(style):
    lines = []
    for sel, body in rules(style):
        decl = vjs_util.clean_ws(body)
        if decl == "": continue
        lines.append(sel.strip() + " { " + decl + " }")
    if len(lines) == 0: return ""
    return "\n".join(lines) + "\n"
