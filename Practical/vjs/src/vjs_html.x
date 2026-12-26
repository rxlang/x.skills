# vjs_html.x — 第五张反射表 + index.html 自动产出
#
# SectionTable 的每个 sec_<NN>_<name> 是一段 HTML 片段，ctx 带本次编译结果。
# HtmlRegistry 用 dir() 发现、按方法名排序、getattr() 分派，新增一段只加方法。
# 生成器只认「本次编译产出了哪些 .js/.css」，不认识 qjsweb、不建模块图。
import os, vjs_util, vjs_mount

GEN_MARK = "<!-- vjs:generated -->"
RUNTIME = "vue.runtime.esm-browser.js"

HEAD = """<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <title>vjs demo</title>
  @MARK@
  <!-- 改 .vue 后重跑 xen vjs -->
  <!-- importmap 必须排在第一个 module script 之前，且只能有一个 -->
  <script type="importmap">
  { "imports": { "vue": "./@RUNTIME@" } }
  </script>
"""

class SectionTable:
    """每个 sec_<NN>_<name> 返回一段 HTML；名字里的序号决定拼接顺序"""

    def sec_10_head(self, ctx):
        return HEAD.replace("@MARK@", GEN_MARK).replace("@RUNTIME@", RUNTIME)

    def sec_20_styles(self, ctx):
        lines = []
        allc = ctx.get("all") ?? ctx["components"]
        for c in allc:
            if c["css"] != None:
                lines.append("  <link rel=\"stylesheet\" href=\"./" + os.path.basename(c["css"]) + "\">")
        return "\n".join(lines) + ("\n" if len(lines) > 0 else "")

    def sec_25_headclose(self, ctx):
        return "</head>\n<body>\n"

    def sec_30_body(self, ctx):
        lines = []
        for c in ctx["components"]:
            lines.append("  <div id=\"" + c["name"][0].lower() + c["name"][1:] + "\"></div>")
        return "\n".join(lines) + ("\n" if len(lines) > 0 else "")

    def sec_40_module(self, ctx):
        lines = ["  <!-- 按加载顺序加 script 行，依赖交给浏览器自己加载 -->",
                 "  <script type=\"module\">",
                 "    import { createApp } from 'vue'"]
        for c in ctx["components"]:
            lines.append("    import " + c["name"] + " from './" + os.path.basename(c["js"]) + "'")
        for c in ctx["components"]:
            ident = c["name"][0].lower() + c["name"][1:]
            props = ctx["mounts"].lookup(c["name"])
            arg = c["name"] if props == "" else c["name"] + ", " + props
            lines.append("    createApp(" + arg + ").mount('#" + ident + "')")
        lines.append("  </script>")
        return "\n".join(lines) + "\n"

    def sec_50_tail(self, ctx):
        return "</body>\n</html>\n"

    def describe(self):
        return "SectionTable: 每个 sec_<NN>_<name> 是一段 HTML 片段"

class HtmlRegistry:
    def __init__(self, private table):
        self.names = []
        self.scan()

    def scan(self):
        for n in dir(self.table):
            if n.startswith("sec_"):
                self.names.append(n[4:])
        self.names.sort()

    def render(self, ctx):
        parts = []
        for n in self.names:
            fn = getattr(self.table, "sec_" + n)
            parts.append(fn(ctx))
        return "".join(parts)

    def supported(self):
        return self.names

    def describe(self):
        lines = []
        for n in self.names:
            fn = getattr(self.table, "sec_" + n)
            lines.append("  " + n + " -> " + fn.__name__)
        return "HTML 片段表（dir 自动发现，名字序号定序）:\n" + "\n".join(lines)

def make_registry():
    return HtmlRegistry(SectionTable())

# 产物落到 --out= 子目录时，把预置标准件一起带过去（不打包、不整合，只是拷贝）
def ensure_runtime(out_dir):
    target = os.path.join(out_dir, RUNTIME)
    if os.isfile(target): return False
    if not os.isfile(RUNTIME): return False
    vjs_util.write_atomic(target, vjs_util.read_text(RUNTIME))
    return True

def generate(out_dir, components, *, all_components=None, force=False):
    path = os.path.join(out_dir, "index.html")
    if os.isfile(path):
        old = vjs_util.read_text(path)
        if GEN_MARK not in old and not force:
            vjs_util.die("vjs: " + path + " 不是自动生成文件，未覆盖；如需覆盖用 --force-index")
    mounts = vjs_mount.make_registry()
    reg = make_registry()
    if all_components == None: all_components = components
    ctx = {"components": components, "all": all_components, "mounts": mounts}
    html = reg.render(ctx)
    vjs_util.write_atomic(path, html)
    return {"path": path, "components": len(components),
            "sections": len(reg.supported()), "mounts": len(mounts.supported()),
            "runtime": ensure_runtime(out_dir)}
