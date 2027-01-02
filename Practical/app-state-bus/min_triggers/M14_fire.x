import class app.*
count = ref(0)
def submit(): count.value = count.value + 1
a = create_app({"setup": lambda: {"count": count, "submit": submit},
                "template": "<panel><button @click='submit()'>加</button><b>{{ count.value }}</b></panel>"})
a.mount("#")
log = []
s = watch(count, lambda nv, ov: log.append(str(ov) + "->" + str(nv)))
def find(v, tag):
    if isinstance(v, VNode) and v.tag == tag: return v
    if isinstance(v, VNode):
        for c in v.children:
            r = find(c, tag)
            if r != None: return r
    return None
find(a.tree, "button").fire("click")
print("fire 那一行里 watch 已跑:", log)
print("html:", a.html)
s()
