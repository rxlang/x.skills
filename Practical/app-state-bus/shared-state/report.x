# report.x — 拿共享 VNode 树与状态产出 Markdown，不碰 a.html
import class app.*
from bus import tree_app, snapshot

def to_md(v):
    if isinstance(v, VNode):
        out = ""
        for c in v.children:
            out = out + to_md(c)
        return out
    return "- " + v + "\n"

def report():
    s = snapshot()
    return "# " + s["title"] + " · 剩 " + str(s["left"]) + "\n" + to_md(tree_app.tree)
