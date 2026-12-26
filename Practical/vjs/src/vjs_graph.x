# vjs_graph.x — 轻量模块图
#
# 只记三件事：.vue -> .vue 的 import 边、每段外链 src 文件、内容摘要。
# 不做 HMR、不解析 JS、不跨进程常驻：账本就是输出目录里一份 .vjs-graph.json。
# 摘要变了就重编，并沿依赖边向下游传播；不在 live 集合里的历史产物由账本回收。
import os, re, json, hashlib, vjs_util, vjs_sfc

MANIFEST = ".vjs-graph.json"

def norm(p):
    return os.path.normpath(p)

def manifest_path(out_dir):
    return os.path.join(out_dir, MANIFEST)

def external_files(src_path):
    src = vjs_util.read_text(src_path)
    d = os.path.dirname(src_path)
    if d == "": d = "."
    out = []
    for s in re.findall(r"\bsrc\s*=\s*[\"']([^\"']+)[\"']", src):
        out.append(norm(os.path.join(d, s)))
    return out

def own_digest(src_path):
    """自身内容 + 所有外链 src 文件内容的摘要；改外部文件也会被看见"""
    h = vjs_util.read_text(src_path)
    for f in external_files(src_path):
        h = h + "\n@@" + f + "\n" + vjs_util.read_text(f)
    return hashlib.sha256(h).hexdigest()

def vue_imports(src_path):
    d = vjs_sfc.parse(src_path)
    text = d["normal"] + "\n" + d["setup"]
    out = []
    pat = r"import\s+([A-Za-z_$][\w$]*)\s+from\s+[\"']([^\"']+\.vue)[\"']"
    for name, spec in re.findall(pat, text):
        out.append({"name": name, "spec": spec,
                    "path": norm(os.path.join(d["dir"], spec))})
    return out

def dep_names(node):
    return [d["name"] for d in node["deps"]]

def build(roots):
    """从根 .vue 出发 BFS 收边，再拓扑排序（依赖先编）"""
    nodes = {}
    queue = []
    for p in roots: queue.append(norm(p))
    while len(queue) > 0:
        p = queue[0]
        queue = queue[1:]
        if p in nodes: continue
        if not os.isfile(p):
            vjs_util.die("vjs: 模块图找不到依赖 " + p)
        deps = vue_imports(p)
        nodes[p] = {"path": p, "name": vjs_util.stem(p), "deps": deps,
                    "digest": own_digest(p), "outputs": []}
        for d in deps: queue.append(d["path"])
    # 产物都落同一个 out_dir，不同目录同名 .vue 会互相覆盖：带诊断拒载
    seen = {}
    for p in nodes:
        n = vjs_util.stem(p)
        if n in seen and seen[n] != p:
            vjs_util.die("vjs: 模块图里不同目录存在同名组件 '" + n + "' (" +
                         seen[n] + " 与 " + p + ")，产物会互相覆盖")
        seen[n] = p
    order = []
    while len(order) < len(nodes):
        progress = False
        for p in nodes:
            if p in order: continue
            ready = True
            for d in nodes[p]["deps"]:
                if d["path"] not in order: ready = False
            if ready:
                order.append(p)
                progress = True
        if not progress:
            cyc = []
            for p in nodes:
                if p not in order: cyc.append(p)
            vjs_util.die("vjs: 模块图存在循环依赖: " + ", ".join(cyc))
    return {"order": order, "nodes": nodes}

def load(out_dir):
    p = manifest_path(out_dir)
    if not os.isfile(p): return {}
    try:
        d = json.loads(vjs_util.read_text(p))
        return d
    except Exception:
        return {}

def save(out_dir, graph):
    d = {}
    for p in graph["order"]:
        n = graph["nodes"][p]
        d[n["name"]] = {"digest": n["digest"], "deps": dep_names(n),
                        "outputs": n["outputs"]}
    vjs_util.write_atomic(manifest_path(out_dir), json.dumps(d))

def plan(graph, out_dir, *, force=False):
    """返回要重编的路径、受影响的名字、以及该回收的历史产物"""
    man = load(out_dir)
    changed = []
    for p in graph["order"]:
        n = graph["nodes"][p]
        name = n["name"]
        need = force or name not in man
        if not need:
            old = man[name]
            if old["digest"] != n["digest"]: need = True
            if (old.get("deps") ?? dep_names(n)) != dep_names(n): need = True
        if not need and not os.isfile(os.path.join(out_dir, name + ".js")):
            need = True
        if need: changed.append(name)
    # 失效传播：依赖变了，下游也重编（这里才打破"不传播"）
    guard = 0
    while guard < len(graph["order"]) + 1:
        guard = guard + 1
        grew = False
        for p in graph["order"]:
            n = graph["nodes"][p]
            if n["name"] in changed: continue
            for d in n["deps"]:
                target = d["path"]
                if target in graph["nodes"] and graph["nodes"][target]["name"] in changed:
                    changed.append(n["name"])
                    grew = True
                    break
        if not grew: break
    todo = []
    for p in graph["order"]:
        if graph["nodes"][p]["name"] in changed: todo.append(p)
    live = []
    for p in graph["order"]: live.append(graph["nodes"][p]["name"])
    stale = []
    for name in man:
        if name in live: continue
        if "outputs" in man[name]:
            for f in man[name]["outputs"]:
                full = os.path.join(out_dir, f)
                if os.isfile(full): stale.append(full)
    return {"todo": todo, "all": graph["order"], "changed": changed,
            "live": live, "stale": stale, "old": man}

def collect_outputs(out_dir, name, result):
    out = [os.path.basename(result["js"])]
    if result.get("map") != None:
        out.append(os.path.basename(result["map"]))
    if result["css"] != None:
        out.append(os.path.basename(result["css"]))
    for c in result["customs"]: out.append(os.path.basename(c))
    return out

def describe(graph, plan_info):
    lines = ["轻量模块图: " + str(len(graph["order"])) + " node(s), " +
             str(len(plan_info["todo"])) + " to compile, " +
             str(len(plan_info["stale"])) + " stale output(s)"]
    todo = plan_info["todo"]
    for p in graph["order"]:
        n = graph["nodes"][p]
        ds = dep_names(n)
        mark = " *" if p in todo else "  "
        lines.append("  " + mark + n["name"] + " <- " +
                     (", ".join(ds) if len(ds) > 0 else "(root)") +
                     "  [" + n["digest"][:8] + "]")
        if len(n["outputs"]) > 0:
            lines.append("      -> " + ", ".join(n["outputs"]))
    return "\n".join(lines)
