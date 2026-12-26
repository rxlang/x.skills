# 标准库能力层：cordis / proxy / buildgraph / sourcemap / registry / util.ServiceLoader
import cordis
import proxy
import buildgraph
import sourcemap
import util

# cordis：Context 服务注入与事件
ctx = cordis.Context()
ctx.provide("answer", 42)
assert ctx.get("answer") == 42
assert ctx.require("answer") == 42

# proxy：子类代理（环绕拦截）
def handler(pr, method, args, proceed):
    return proceed() + 1
class Calc:
    def add(self, a, b): return a + b
p = proxy.create(Calc(), handler)
assert p.add(2, 3) == 6

# sourcemap：Source Map v3
sm = sourcemap.SourceMap("out.js")
sm.add_mapping(1, 1, 1, 1, "in.x")
sm.set_source_content("in.x", "print(1)")
assert len(sm.sources()) == 1 and len(sm.mappings()) > 0

# buildgraph：增量 DAG
g = buildgraph.Graph()
g.add("a", inputs=["src.txt"], outputs=["a.out"], executor=lambda n: "a")
print("10_framework_layer OK")
