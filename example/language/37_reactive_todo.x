# 37 Vue 原生响应式实战：Todo 应用（含计算派生、副作用订阅、事件派发、组件双向绑定）
# 覆盖：ref / reactive / computed / watch / watch_effect / is_ref / stop、
#       create_app().mount()、{{}}、:attr、@evt（可赋值）、v-bind、v-if、v-for 双变量、
#       原生 v-model、组件 define_model 双向 wire、VNode.fire

import class app.*

def make_todo_app():
    draft = ref("")
    show_done = ref(True)
    items = ref([
        {"text": "read docs", "done": False},
        {"text": "write demo", "done": True},
    ])
    meta = reactive({"filter": "all"})

    def add():
        t = draft.value.strip()
        if t != "":
            items.value = items.value + [{"text": t, "done": False}]
            draft.value = ""

    def toggle(text):                   # 按文本定位，避免过滤后的 v-for 索引与源列表错位
        out = []
        for it in items.value:
            if it["text"] == text:
                out.append({"text": it["text"], "done": not it["done"]})
            else:
                out.append(it)
        items.value = out               # 整体写回：触发 ref 订阅

    def visible():
        if show_done.value:
            return items.value
        out = []
        for it in items.value:
            if not it["done"]:
                out.append(it)
        return out

    def remaining():
        n = 0
        for it in items.value:
            if not it["done"]:
                n += 1
        return n

    return {
        "draft": draft, "show_done": show_done, "items": items, "meta": meta,
        "add": add, "toggle": toggle,
        "visible": computed(visible), "remaining": computed(remaining),
    }

# 组件：define_model 与父级 show_done 双向 wire
def make_switch():
    checked = define_model(True)
    return {"checked": checked}

tpl = "<div>" + \
      "<h3>Todo ({{ remaining.value }} left)</h3>" + \
      "<input v-model='draft.value' />" + \
      "<button @click='add()'>add</button>" + \
      "<MySwitch v-model='show_done' />" + \
      "<ul>" + \
      "<li v-for='(i, t) in visible.value'>" + \
      "<span :class='\"done\" if t[\"done\"] else \"open\"'>{{ t[\"text\"] }}</span>" + \
      "<button @click='toggle(t[\"text\"])'>toggle</button>" + \
      "</li>" + \
      "</ul>" + \
      "</div>"

a = create_app({
    "setup": make_todo_app,
    "components": {"MySwitch": {"setup": make_switch,
                                "template": "<input v-model='checked' />"}},
    "template": tpl,
})

def find_tag(node, tag):
    if not isinstance(node, VNode):
        return None
    if node.tag == tag:
        return node
    for c in node.children:
        r = find_tag(c, tag)
        if r is not None:
            return r
    return None

tree = a.mount("#")
assert "Todo (1 left)" in a.html, a.html
assert "read docs" in a.html and "write demo" in a.html
assert 'class="done"' in a.html and 'class="open"' in a.html

# 原生 v-model：input 事件写回 draft.value
inputs = []
def collect_inputs(node):
    if not isinstance(node, VNode):
        return
    if node.tag == "input":
        inputs.append(node)
    for c in node.children:
        collect_inputs(c)
collect_inputs(tree)
assert len(inputs) == 2, str(len(inputs))       # 原生 input + 子组件 input
inputs[0].fire("input", "ship release")          # draft.value = "ship release"
assert a.html.count("ship release") == 1         # 仅输入框；尚未点击 add

find_tag(tree, "button").fire("click")            # add() 同时清空 draft
assert a.html.count("<li") == 3 and "Todo (2 left)" in a.html, a.html

# 组件 v-model：子 define_model → 父 show_done（初值为 "True" 字符串）
inputs[1].fire("input", False)
assert "read docs" in a.html and "write demo" not in a.html, a.html

# @click 事件：toggle(0) 把 read docs 标为已完成
buttons = []
def collect_buttons(node):
    if not isinstance(node, VNode):
        return
    if node.tag == "button" and node.children and node.children[0] == "toggle":
        buttons.append(node)
    for c in node.children:
        collect_buttons(c)
collect_buttons(a.tree)                   # 每个事件闭包捕获各自 v-for 迭代的作用域快照
assert len(buttons) == 2, str(len(buttons))
buttons[-1].fire("click")                 # 切换 "ship release"（read docs 仍未完成）
assert "Todo (1 left)" in a.html and "ship release" not in a.html, a.html

# ---- 独立响应式订阅：watch / watch_effect + stop() ----
n = ref(1)
seen = []
stop = watch(n, lambda nv, ov: seen.append([ov, nv]))
eff = []
stop_eff = watch_effect(lambda: eff.append(n.value))
assert is_ref(n) and not is_ref(42)
n.value = 2
assert seen == [[1, 2]] and eff == [1, 2], str((seen, eff))
stop()
stop_eff()
n.value = 3
assert len(seen) == 1 and len(eff) == 2          # 取消后不再触发

print("REACTIVE_TODO PASSED")
