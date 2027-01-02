# 05 VNode 事件 -> ref 写入 -> 跨模块 watch 链，全程 VM 内、零 DOM
import class app.*

count = ref(0)

def submit():
    count.value = count.value + 1

app = create_app({"setup": lambda: {"count": count, "submit": submit},
                  "template": "<panel><button @click='submit()'>加</button><b>{{ count.value }}</b></panel>"})
app.mount("#")

def find(v, tag):
    if isinstance(v, VNode) and v.tag == tag:
        return v
    if isinstance(v, VNode):
        for c in v.children:
            r = find(c, tag)
            if r != None:
                return r
    return None
