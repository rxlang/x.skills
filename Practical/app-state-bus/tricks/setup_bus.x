# 10 create_app 的 setup 只执行一次并缓存：整个 VM 里天然的模块级组件单例
import class app.*

calls = [0]

def setup():
    calls[0] = calls[0] + 1
    print("  [setup] 第", calls[0], "次执行")
    return {"n": ref(3)}

app = create_app({"setup": setup, "template": "<card><b>{{ n.value }}</b></card>"})
app.mount("#")

extend VNode:
    def tags(self):
        out = [self.tag]
        for c in self.children:
            if isinstance(c, VNode):
                out = out + c.tags()
        return out
