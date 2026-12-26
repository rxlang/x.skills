# vjscc.x — 一次性进程入口（x.json scripts: xen vjs）
# 纯 x，零 nodejs / 零 C 桥接 / 零打包 / 无 HMR 常驻图。
import os, sys, vjs_util, vjs_api, vjs_reflect, vjs_macro, vjs_sfc, vjs_concepts

# concept 定义在 vjs_concepts.x 里，从模块命名空间取出（收口层的模块导出面）
DirectiveHandler = getattr(vjs_concepts, "DirectiveHandler")
MacroHandler = getattr(vjs_concepts, "MacroHandler")

args = sys.argv[1:]
in_dir = None
out_dir = None
files = []
show_info = False
gen_index = True
force_index = False
use_graph = True
force = False
show_graph = False
gen_map = False
for a in args:
    if a == "--info": show_info = True
    elif a == "--no-index": gen_index = False
    elif a == "--force-index": force_index = True
    elif a == "--no-graph": use_graph = False
    elif a == "--graph-info": show_graph = True
    elif a == "--force": force = True
    elif a == "--sourcemap": gen_map = True
    elif a.startswith("--out="): out_dir = a[6:]
    elif a.startswith("--dir="): in_dir = a[6:]
    elif a.startswith("--in="): in_dir = a[5:]
    elif a.endswith(".vue"): files.append(a)
    elif os.isdir(a): in_dir = a

# 从目录输入：不指定 --out 时就地产出，指定则全部产物（含 index/runtime）落目标目录
if out_dir == None: out_dir = in_dir if in_dir != None else "."
src_dir = in_dir if in_dir != None else "."

reg = vjs_reflect.make_registry()
if show_info:
    t = vjs_reflect.DirectiveTable()
    print("concept DirectiveHandler.__methods__ = " + str(DirectiveHandler.__methods__))
    print("指令表满足约束: " + str(t instanceof DirectiveHandler))
    print("宏表满足约束: " + str(vjs_macro.MacroTable() instanceof MacroHandler))
    print(vjs_api.info(reg))
    for f in files:
        print(vjs_sfc.describe(f))
else:
    if len(files) == 0: files = vjs_api.discover(src_dir)
    if not os.isdir(out_dir): os.makedirs(out_dir)
    try:
        done = vjs_api.compile_all(files, out_dir, verbose=True,
                                   gen_index=gen_index, force_index=force_index,
                                   use_graph=use_graph, force=force,
                                   show_graph=show_graph, gen_map=gen_map)
        print("vjs done: " + str(len(done)) + " component(s), no bundle, no HMR")
    except vjs_util.VjsError as e:
        print("vjs 错误: " + str(e))
        sys.exit(1)
