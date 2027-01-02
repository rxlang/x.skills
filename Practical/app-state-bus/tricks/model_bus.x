# 06 同一个 define_model ref 被多个文件共享，v-model 的 wire 也只做一次
import class app.*

model = define_model("空气")
wires = []

def child_setup():
    wires.append("child")
    return {"m": model}

app = create_app({
    "setup": lambda: {"model": model},
    "components": {"MyInput": {"setup": child_setup,
        "template": "<input v-model='m' /><span>{{ m.value }}</span>"}},
    "template": "<box><MyInput v-model='model' /></box>"})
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
