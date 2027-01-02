# 同一棵 VNode 树，渲染成 HTML 之外的东西
# x-lang 内核 app 模块：模板/VNode/响应式是语言内对象，a.html 只是其中一种序列化
import class app.*
import json

title = ref("空气清单")
items = ref(["写示例", "跑回归", "看截图"])
done = ref(1)
left = computed(lambda: len(items.value) - done.value)

# 模板方言照写，但产出什么由我们自己的 render 决定
def setup():
    return {"title": title, "items": items, "left": left}

tpl = "<section id='board' class='todo'>"
tpl = tpl + "<h2>{{ title.value }} · 剩 {{ left.value }}</h2>"
tpl = tpl + "<ul><li v-for='x in items.value'>{{ x }}</li></ul>"
tpl = tpl + "<footer @click='noop'>end</footer></section>"

a = create_app({"setup": setup, "template": tpl})
a.mount("#")

# ---- 渲染器 1：缩进树（调试 / TUI） ----
def tree_text(v, depth):
    pad = "  " * depth
    if isinstance(v, VNode):
        out = pad + v.tag + " " + json.dumps(v.props)
        for c in v.children:
            out = out + "\n" + tree_text(c, depth + 1)
        return out
    return pad + "#text " + str(v)

# ---- 渲染器 2：JSON（配置 / 跨进程数据） ----
def to_json(v):
    if isinstance(v, VNode):
        return {"tag": v.tag, "props": v.props,
                "children": [to_json(c) for c in v.children]}
    return {"text": v}

# ---- 渲染器 3：Markdown（文档 / 报告） ----
def to_md(v, depth):
    if not isinstance(v, VNode):
        return str(v)
    body = "".join(to_md(c, depth + 1) for c in v.children)
    if v.tag == "h2":
        return "\n## " + body + "\n"
    if v.tag == "li":
        return "\n- " + body
    if v.tag == "footer":
        return "\n---\n" + body + "\n"
    return body

# ---- 渲染器 4：自定义 DSL（喂给别的编译器） ----
def to_sexp(v):
    if not isinstance(v, VNode):
        return "@" + str(v)
    s = "(" + v.tag
    for k in v.props.keys():
        s = s + " :" + k + " " + json.dumps(v.props[k])
    for c in v.children:
        s = s + " " + to_sexp(c)
    return s + ")"

# ---- 渲染器 5：扁平事件表（只抽 on_* 行为） ----
def collect_events(v, acc):
    if isinstance(v, VNode):
        for k in v.props.keys():
            if k.startswith("on_"):
                acc.append([v.tag, k])
        for c in v.children:
            collect_events(c, acc)
    return acc

print("=== 语言自带的 html（仅作对照） ===")
print(a.html)

print()
print("=== 1. 缩进树 ===")
print(tree_text(a.tree, 0))

print()
print("=== 2. JSON ===")
print(json.dumps(to_json(a.tree)))

print()
print("=== 3. Markdown ===")
print(to_md(a.tree, 0))

print()
print("=== 4. S-expression DSL ===")
print(to_sexp(a.tree))

print()
print("=== 5. 事件表 ===")
print(collect_events(a.tree, []))

print()
print("=== 6. 响应式写 -> 所有渲染器跟着变（不订阅 html） ===")
stop = watch(left, lambda nv, ov: print("  watch(left):", ov, "->", nv,
                                        " md:", to_md(a.tree, 0).strip()[:24]))
items.value = items.value + ["装应用"]
done.value = 3
print("  json 尾部:", json.dumps(to_json(a.tree))[-90:])
print("  sexp:", to_sexp(a.tree))
print("  html 也同步（但这次没人用它）:", a.html)
stop()

print()
print("=== 7. 完全不用模板：h() 手搓 VNode + 自己序列化 ===")
raw = h("packet", {"type": "air"}, ["payload", h("len", None, ["67"])])
print("  VNode.html():", raw.html())     # VNode 的 html 是方法（app 的 a.html 才是字符串属性）
print("  自渲染:", to_sexp(raw), "|", json.dumps(to_json(raw)))

print()
print("=== 8. 响应式原语单独用：不建 app、不碰 VNode ===")
n = ref(2)
sq = computed(lambda: n.value * n.value)
print("  先读一次 sq.value（computed 首次被读才建立依赖）:", sq.value)
acc = []
s = watch(sq, lambda nv, ov: acc.append(str(ov) + "->" + str(nv)))
n.value = 9
s()
print("  computed:", sq.value, " 订阅记录:", acc)
