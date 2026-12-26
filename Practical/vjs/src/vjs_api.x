# vjs_api.x — 门面：一次编译 / 批量编译
# 默认走轻量模块图：收 .vue import 边、摘要增量、失效向上下游传播、历史产物回收。
# --no-graph 可退回"只看根目录、不传播"的老行为。
import os, re, json, sourcemap, vjs_util, vjs_sfc, vjs_template, vjs_style, vjs_emit, vjs_reflect, vjs_meta, vjs_html, vjs_mount, vjs_graph

def build_source_map(sfc, js):
    """Source Map v3：生成行按段映射回 .vue 的 <script> / <template> 行。
    语言自带 sourcemap 模块出 VLQ 与 JSON，编译器不再手拼映射串。"""
    src_lines = sfc["src"].split("\n")
    tpl_line = 1
    script_line = 1
    for i in range(len(src_lines)):
        if "<template" in src_lines[i]: tpl_line = i + 1
        if "<script" in src_lines[i]: script_line = i + 1
    gen_lines = js.split("\n")
    render_from = -1
    render_to = -1
    for i in range(len(gen_lines)):
        if gen_lines[i].startswith("function render("): render_from = i
        if gen_lines[i] == "__sfc__.render = render;": render_to = i
    b = sourcemap.SourceMap(file=sfc["name"] + ".js",
                            source=os.path.basename(sfc["name"] + ".vue"))
    for i in range(len(gen_lines)):
        if gen_lines[i] == "": continue
        sl = script_line
        if render_from >= 0 and i > render_from and (render_to < 0 or i < render_to):
            sl = tpl_line + (i - render_from - 1)
        b.add_mapping(i + 1, 1, min(sl, len(src_lines)), 1,
                      os.path.basename(sfc["name"] + ".vue"))
    b.set_source_content(os.path.basename(sfc["name"] + ".vue"), sfc["src"])
    return b.to_json()

def compile_sfc(src_path, out_dir, reg, *, gen_map=False):
    sfc = vjs_sfc.parse(src_path)
    setup_info = vjs_sfc.analyze_setup(sfc["setup"], reg.macros)
    normal_info = vjs_sfc.analyze_normal(sfc["normal"])
    comps = [d["name"] for d in vjs_graph.vue_imports(src_path)]
    compiled = vjs_template.compile(sfc["template"], reg, comps)
    js = vjs_emit.build(sfc, setup_info, compiled, normal_info)
    js_path = os.path.join(out_dir, sfc["name"] + ".js")
    map_path = None
    if gen_map:
        map_path = js_path + ".map"
        vjs_util.write_atomic(map_path, build_source_map(sfc, js))
        js = js + "//# sourceMappingURL=" + sfc["name"] + ".js.map\n"
    vjs_util.write_atomic(js_path, js)
    css_path = None
    css = ""
    for block in sfc["styles"]:
        if block["scoped"]: css = css + vjs_style.compile_scoped(block["css"], sfc["sid"])
        else: css = css + vjs_style.compile_global(block["css"])
    if css != "":
        css_path = os.path.join(out_dir, sfc["name"] + ".css")
        vjs_util.write_atomic(css_path, css)
    custom_paths = []
    for b in sfc["customs"]:
        cp = os.path.join(out_dir, sfc["name"] + "." + b["tag"] + "." + b["ext"])
        # 就地输出时产物可能与 src 输入同名：源文件本身就是产物，绝不覆盖它
        origin = ""
        if b["src"] != "": origin = os.path.join(sfc["dir"], b["src"])
        origin = re.sub(r"^\./", "", origin)
        cp_norm = re.sub(r"^\./", "", cp)
        if origin == "": vjs_util.write_atomic(cp, b["content"] + "\n")
        elif origin != cp_norm: vjs_util.write_atomic(cp, b["content"] + "\n")
        custom_paths.append(cp_norm)
    return {"name": sfc["name"], "js": js_path, "map": map_path, "css": css_path,
            "sid": sfc["sid"], "helpers": compiled["helpers"],
            "customs": custom_paths}

def result_from_disk(name, out_dir):
    """未重编的组件：从磁盘上已有的产物重建描述（只用于 index / 账本）"""
    cp = os.path.join(out_dir, name + ".css")
    css = cp if os.isfile(cp) else None
    return {"name": name, "js": os.path.join(out_dir, name + ".js"),
            "map": None, "css": css, "sid": "", "helpers": [], "customs": []}

def compile_all(paths, out_dir, *, verbose=True, gen_index=True,
                force_index=False, use_graph=True, force=False, show_graph=False,
                gen_map=False):
    # 仅关键字参数：verbose / gen_index / force_index 只能显式关键字传
    reg = vjs_reflect.make_registry()
    if use_graph:
        graph = vjs_graph.build(paths)
        p = vjs_graph.plan(graph, out_dir, force=force)
        roots = [vjs_util.stem(vjs_graph.norm(x)) for x in paths]
        # 外链 src 文件可能是别处的产物，但绝不能被回收（同名保护同理）
        protected = []
        for path in graph["order"]:
            for f in vjs_graph.external_files(path):
                protected.append(re.sub(r"^\./", "", f))
        # 被别的组件 import 的 .vue 是依赖，不再作为独立应用挂载
        for path in graph["order"]:
            for d in graph["nodes"][path]["deps"]:
                nm = vjs_util.stem(d["path"])
                if nm in roots: roots.remove(nm)
        for f in p["stale"]:
            rel = re.sub(r"^\./", "", f)
            if rel in protected: continue
            os.remove(f)
            if verbose: print("vjs: - stale " + f)
        results = {}
        for path in p["all"]:
            name = vjs_util.stem(path)
            if path in p["todo"]:
                r = compile_sfc(path, out_dir, reg, gen_map=gen_map)
                if verbose:
                    extra = " + " + r["css"] if r["css"] != None else ""
                    print("vjs: " + path + " -> " + r["js"] + extra + "  " + r["sid"])
                    for cp in r["customs"]: print("vjs:   custom -> " + cp)
            else:
                r = result_from_disk(name, out_dir)
            results[name] = r
            if path in p["todo"]:
                outs = vjs_graph.collect_outputs(out_dir, name, r)
            else:
                # 没重编时别用 result_from_disk 重算，否则 custom 产物会被误判成 stale 回收
                outs = p["old"].get(name, {}).get("outputs") ?? vjs_graph.collect_outputs(out_dir, name, r)
            graph["nodes"][path]["outputs"] = outs
            # 同一组件上次产出的文件这次不再产出 -> 回收
            if p["old"].get(name)?["outputs"] != None:
                for f in p["old"][name]["outputs"]:
                    full = os.path.join(out_dir, f)
                    rel = re.sub(r"^\./", "", full)
                    if rel in protected: continue
                    if f not in outs and os.isfile(full):
                        os.remove(full)
                        if verbose: print("vjs: - stale " + full)
        vjs_graph.save(out_dir, graph)
        if show_graph: print(vjs_graph.describe(graph, p))
        done = [results[n] for n in roots]
        all_components = [results[graph["nodes"][path]["name"]] for path in p["all"]]
        if gen_index:
            idx = vjs_html.generate(out_dir, done, all_components=all_components,
                                    force=force_index)
            if verbose:
                rt = " + runtime" if idx["runtime"] else ""
                print("vjs: " + idx["path"] + " -> " + str(idx["components"]) +
                      " mount(s), " + str(idx["sections"]) + " section(s)" + rt)
        return done
    done = []
    for p in paths:
        try:
            r = compile_sfc(p, out_dir, reg, gen_map=gen_map)
            done.append(r)
            if verbose:
                extra = " + " + r["css"] if r["css"] != None else ""
                print("vjs: " + p + " -> " + r["js"] + extra + "  " + r["sid"])
                for cp in r["customs"]: print("vjs:   custom -> " + cp)
        except vjs_util.VjsError:
            raise
    if gen_index:
        idx = vjs_html.generate(out_dir, done, force=force_index)
        if verbose:
            rt = " + runtime" if idx["runtime"] else ""
            print("vjs: " + idx["path"] + " -> " + str(idx["components"]) +
                  " mount(s), " + str(idx["sections"]) + " section(s)" + rt)
    return done

def discover(d):
    return [os.path.join(d, n) for n in sorted(os.listdir(d)) if n.endswith(".vue")]

def info(reg):
    # dir() 自动发现的指令表 + helper 协议表
    flags = []
    for v in [1, 8, 9, 16, 64, 256, -2]:
        flags.append(vjs_meta.flag_comment(v))
    lines = [reg.describe(),
             reg.mods.describe(),
             reg.macros.describe(),
             vjs_mount.make_registry().describe(),
             vjs_html.make_registry().describe(),
             "可用 PatchFlags: " + "; ".join(flags),
             "可用 helper: " + ", ".join(sorted(vjs_meta.HELPERS.keys()))]
    return "\n".join(lines)
