# cases/09_task_pipeline.x — 增量 DAG 流水线 + defer 资源清理
import buildgraph
import os

D = "/tmp/x_skills_task_pipeline"
if os.path.exists(D):
    import shutil
    shutil.rmtree(D)
os.makedirs(D)
src = D + "/src.txt"
a_out = D + "/a.out"
b_out = D + "/b.out"
open(src, "w").write("3")

def wf(p, s):
    open(p, "w").write(s)

log = []
def executor(node):
    log.append(node.id)
    if node.id == "a":
        wf(a_out, "A:" + open(src, "r").read())
    else:
        wf(b_out, "B:" + open(a_out, "r").read())
    return node.id

g = buildgraph.Graph()
g.add("a", inputs=[src], outputs=[a_out], stamp="v1")
g.add("b", inputs=[a_out], outputs=[b_out], deps=["a"], stamp="v1")
ledger = D + "/ledger.json"

def run():
    defer log.append("cleanup")
    res = g.build(executor, ledger)
    assert res.built == ["a", "b"]
run()
assert log == ["a", "b", "cleanup"]
assert open(b_out, "r").read() == "B:A:3"
# 第二次构建无脏节点
plan2 = g.plan(ledger)
assert len(plan2.dirty) == 0 and plan2.up_to_date == True
print("09_task_pipeline OK")
