# advanced-features/incremental_pipeline.x — 用 buildgraph 搭增量构建 DAG
import buildgraph
import os

D = "/tmp/x_skills_pipeline"
if os.path.exists(D):
    import shutil
    shutil.rmtree(D)
os.makedirs(D)

def wf(p, s):
    with open(p, "w") as f: f.write(s)

src = D + "/src.txt"
a_out = D + "/a.out"
b_out = D + "/b.out"
wf(src, "v1")

built = []
def executor(node):
    built.append(node.id)
    if node.id == "a":
        wf(a_out, "A:" + open(src, "r").read())
    else:
        wf(b_out, "B:" + open(a_out, "r").read())
    return node.id

g = buildgraph.Graph()
g.add("a", inputs=[src], outputs=[a_out], stamp="v1")
g.add("b", inputs=[a_out], outputs=[b_out], deps=["a"], stamp="v1")

ledger = D + "/ledger.json"
plan1 = g.plan(ledger)
res1 = g.build(executor, ledger)
assert len(plan1.dirty) == 2
assert res1.built == ["a", "b"] and os.path.exists(b_out)

plan2 = g.plan(ledger)
assert len(plan2.dirty) == 0 and plan2.up_to_date == True

wf(src, "v2-changed-length-to-bump-fingerprint")
plan3 = g.plan(ledger)
assert "a" in plan3.dirty and "b" in plan3.dirty
print("incremental_pipeline OK")
