import class app.*
rows = ref(["写示例", "跑回归"])
a = create_app({"setup": lambda: {"rows": rows},
                "template": "<sql><row v-for='x in rows.value'>{{ x }}</row></sql>"})
a.mount("#")
def texts(v):
    out = []
    for c in v.children:
        if isinstance(c, VNode):
            for t in c.children:
                if not isinstance(t, VNode): out = out + [t]
    return out
print("app.html 是:", type(a.html).__name__, "=", a.html)
print("自定义渲染 SQL:")
for t in texts(a.tree): print("  INSERT INTO task(name) VALUES ('" + t + "');")
src = "generated = [" + ", ".join(["'" + t + "'" for t in texts(a.tree)]) + "]"
print("折成源码:", src)
exec(compile(src, "<ir>", "exec"))
print("exec 后 generated:", generated)
