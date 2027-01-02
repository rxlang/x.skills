# 04 模板树当 IR：同一棵 VNode 编译成 SQL / S-expr / Markdown，
#    最后把树折成 x 源码字面量，compile + exec 自举出变量
import class app.*

extend VNode:
    def tags(self):
        out = [self.tag]
        for c in self.children:
            if isinstance(c, VNode):
                out = out + c.tags()
        return out

rows = ref(["写示例", "跑回归", "看截图"])
a = create_app({"setup": lambda: {"rows": rows},
                "template": "<sql><row v-for='x in rows.value'>{{ x }}</row></sql>"})
a.mount("#")

def texts(v):
    out = []
    for c in v.children:
        if isinstance(c, VNode):
            for t in c.children:
                if not isinstance(t, VNode):
                    out = out + [t]
    return out

def to_sql(v):
    out = []
    for t in texts(v):
        out = out + ["INSERT INTO task(name) VALUES ('" + t + "');"]
    return out

def to_sexpr(v):
    out = "(sql"
    for t in texts(v):
        out = out + " (row " + t + ")"
    return out + ")"

def to_md(v):
    out = "# tasks\n"
    for t in texts(v):
        out = out + "- " + t + "\n"
    return out

print("tags via 管道:", a.tree |> _.tags() |> len)
print("SQL:")
for q in to_sql(a.tree): print(" ", q)
print("S-expr:", to_sexpr(a.tree))
print("Markdown:\n" + to_md(a.tree))

# 自举：树 -> x 源码字面量 -> code 对象 -> exec
def to_lit(v):
    out = "["
    for t in texts(v):
        out = out + "'" + t + "', "
    return out + "]"

src = "generated = " + to_lit(a.tree)
print("生成源码:", src)
code = compile(src, "<vnode-ir>", "exec")
exec(code)
print("exec 后 generated:", generated)

rows.value = rows.value + ["再编译"]
a.force_update()
print("改状态后 SQL:")
for q in to_sql(a.tree): print(" ", q)
