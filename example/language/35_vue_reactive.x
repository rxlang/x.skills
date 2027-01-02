# 35 Vue 风格响应式原语（语言内核 app 模块）
# 覆盖：ref/computed/reactive/watch/watch_effect、create_app + 模板
#       ({{}} / :attr / @click / v-if / v-for / v-bind 展开 / v-model)、
#       组件 + define_model 双向绑定、import class app.* 通配导入

import class app.*

# ---- 响应式状态 ----
n = ref(1)
doubled = computed(lambda: n.value * 2)
assert doubled.value == 2

counter = reactive({"count": 0})
counter.count += 1                       # 点号读写（等价 counter["count"]）
assert counter.count == 1

changes = []
watch(n, lambda nv, ov: changes.append((ov, nv)))
n.value = 5
assert changes == [(1, 5)], str(changes)

seen = []
watch_effect(lambda: seen.append(n.value))
n.value = 6
assert seen[-1] == 6

# ---- 组件模板：插值 / 事件 / v-if / v-for / v-bind 展开 ----
def make_page():
    show = ref(True)
    items = ref(["a", "b"])
    attrs = ref({"class": "box", "data-kind": "demo"})
    def toggle():
        show.value = not show.value
    return {"show": show, "items": items, "attrs": attrs, "toggle": toggle}

app = create_app({
    "setup": make_page,
    "template": "<div>" +
                "<button @click='toggle()'>t</button>" +
                "<p v-if='show.value'>visible</p>" +
                "<li v-for='it in items.value'>{{ it }}</li>" +
                "<span v-bind='attrs.value'>bind</span>" +
                "</div>",
})
tree = app.mount("#")
assert "visible" in app.html and "box" in app.html and "demo" in app.html
assert app.html.count("<li") == 2

def find_tag(node, tag):
    if node.tag == tag:
        return node
    for c in node.children:
        r = find_tag(c, tag)
        if r is not None:
            return r
    return None

find_tag(tree, "button").fire("click")      # 事件 → 响应式 → 自动重渲染
assert "visible" not in app.html, app.html

# ---- 组件 + define_model 双向绑定 ----
def make_child():
    m = define_model("")
    return {"m": m}

parent_state = ref("start")
def make_parent():
    return {"title": parent_state}

app2 = create_app({
    "setup": make_parent,
    "components": {"MyInput": {"setup": make_child,
                               "template": "<input v-model='m' />" +
                                           "<span>{{ m.value }}</span>"}},
    "template": "<div><MyInput v-model='title' /></div>",
})
app2.mount("#")
assert "start" in app2.html, app2.html       # 初始值父 → 子同步
find_tag(app2.tree, "input").fire("input", "changed")
assert "changed" in app2.html, app2.html     # 子 → 父写回

print("VUE_REACTIVE PASSED")
