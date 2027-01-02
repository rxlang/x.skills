# 14 响应式配置编辑器（综合实战）
# 组合：extension type 名义新类型 + Swift 属性包装器/观察器/下标 + by 委托 +
#       extension 类型扩展 + 函数类型注解 + Functor 管道 + 表达式化语法 +
#       Vue 原生 app 响应式原语（ref/reactive/computed/watch_effect/stop、
#       v-model 原生与 define_model 组件双向、v-bind 展开、:attr、@click、v-for）
#
# 边界提示（模板表达式用 x-lang 语法，不是 JS）：
#   - 三元写 `a if cond else b`，不写 `cond ? a : b`；
#   - ref 在模板中要写 `.value`；reactive 字典支持点号/下标读键，普通 dict 只能下标；
#   - 同节点 v-if 先于 v-for 求值，不能引用循环变量；
#   - reactive 是键级触发：替换整个键会触发，原地 list.append 不会；
#   - v-for 内 @evt 闭包捕获当轮迭代的作用域快照，操作当前树节点。

import class app.*

# ---------------------------------------------------------------- 1) 名义新类型
extension type Port = int

def port(v):
    return Port(v)

# ---------------------------------------------------------------- 2) 属性包装器与观察器
class NonEmpty:
    def __init__(self, wrappedValue=""):
        self.stored = wrappedValue.strip()
    wrappedValue:
        get:
            return self.stored
        set(v):
            self.stored = v.strip()

# 委托对象：提供校验与格式化能力
class Validator:
    def __init__(self, tag="check"):
        self.tag = tag
    def valid_port(self, p):
        return p.value >= 1 and p.value <= 65535
    def summary(self):
        return "validator:" + self.tag

class Config by self.val:
    @NonEmpty()
    host = "localhost"                       # 包装器：首次读惰性构造，初值传入 wrappedValue
    port = 8080:                             # 存储属性 + 观察器
        didSet(old):
            self.history.append(str(old) + "->" + str(self.port))

    subscript(key):                          # 下标：__getitem__
        get:
            if key == "host":
                return self.host
            if key == "port":
                return self.port
            return None

    def __init__(self):
        self.history = []
        self.val = Validator("cfg")          # by self.val 委托字段
        self.port = 8080                     # 触发 didSet（惰性初始化 __port_store）

    def is_valid(self):
        return self.host != "" and self.valid_port(port(self.port))  # 委托方法

extension Config:
    def reset(self):
        self.host = "localhost"
        self.port = 8080
        self.history = []

# ---------------------------------------------------------------- 3) 函数类型与类型类管道
type ConfigCheck = (Config) -> bool

def check_cfg(c: Config) -> bool:
    return c.is_valid()

assert check_cfg instanceof ConfigCheck
assert Config().__getitem__("host") == "localhost"

class Result implements Functor:
    def __init__(self, v):
        self.v = v
    def map(self, f):
        return Result(f(self.v))

def double_rate(rate):
    return lambda p: p * 2

cfg0 = Config()
assert cfg0.summary() == "validator:cfg"      # 委托方法
assert (Result(cfg0.port) |> fmap(double_rate(1))).v == 16160

# ---------------------------------------------------------------- 4) 响应式编辑器
def make_editor():
    cfg = Config()
    draft_host = ref(cfg.host)
    draft_port = ref(str(cfg.port))
    status = reactive({"message": "ready", "applied": 0})
    logs = ref([])
    attrs = ref({"class": "editor", "data-kind": "config"})

    def apply():
        p = try:
            int(draft_port.value)
        except ValueError:
            -1
        cfg.host = draft_host.value
        cfg.port = p
        status.message = "ok" if cfg.is_valid() else "invalid"
        status.applied += 1                  # reactive 键级赋值触发
        logs.value = logs.value + [status.message + ":" + cfg.host + ":" + str(cfg.port)]

    def reset():
        cfg.reset()
        draft_host.value = cfg.host
        draft_port.value = str(cfg.port)
        status.message = "reset"

    return {
        "cfg": cfg, "draft_host": draft_host, "draft_port": draft_port,
        "status": status, "logs": logs, "attrs": attrs,
        "apply": apply, "reset": reset,
        "summary": computed(lambda: str(status.applied) + " applied / " + status.message),
    }

def make_field():
    text = define_model("")                  # 组件双向绑定模型
    return {"text": text}

tpl = "<div v-bind='attrs.value'>" + \
      "<MyField v-model='draft_host' />" + \
      "<input v-model='draft_port.value' />" + \
      "<button @click='apply()'>apply</button>" + \
      "<button @click='reset()'>reset</button>" + \
      "<p :class='\"ok\" if status.message == \"ok\" else \"bad\"'>{{ summary.value }}</p>" + \
      "<ul><li v-for='line in logs.value'>{{ line }}</li></ul>" + \
      "</div>"

a = create_app({
    "setup": make_editor,
    "components": {"MyField": {"setup": make_field,
                               "template": "<input v-model='text' /><span>{{ text.value }}</span>"}},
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

def collect(node, tag, out):
    if not isinstance(node, VNode):
        return
    if node.tag == tag:
        out.append(node)
    for c in node.children:
        collect(c, tag, out)

tree = a.mount("#")
assert 'class="editor"' in a.html and 'data-kind="config"' in a.html
assert "0 applied / ready" in a.html and "localhost" in a.html, a.html

inputs = []
collect(tree, "input", inputs)
assert len(inputs) == 2, str(len(inputs))
# 子组件的 input（v-model text）与端口 input（v-model draft_port.value）
inputs[0].fire("input", "api.example")
inputs[1].fire("input", "9090")
assert "api.example" in a.html and "0 applied / ready" in a.html, a.html

buttons = []
collect(tree, "button", buttons)
buttons[0].fire("click")                     # apply()
assert "1 applied / ok" in a.html, a.html
assert "ok:api.example:9090" in a.html, a.html

# 委托校验 + 函数类型
c1 = Config()
assert check_cfg(c1)
c1.host = ""
assert not check_cfg(c1)

# ---------------------------------------------------------------- 5) watch_effect + stop()
ticks = ref(0)
eff_log = []
stop = watch_effect(lambda: eff_log.append(ticks.value))
ticks.value = 1
stop()
ticks.value = 2
assert eff_log == [0, 1], str(eff_log)

print("REACTIVE_EDITOR PASSED")
