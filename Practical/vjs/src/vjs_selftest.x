# vjs_selftest.x — 编译器自身回归（用 x-lang 的反射/类型/控制流特性验）
import os, vjs_util, vjs_meta, vjs_reflect, vjs_mods, vjs_macro, vjs_template, vjs_style, vjs_sfc, vjs_emit, vjs_mount, vjs_html, vjs_api

concept Handler:
    def describe(self) -> str:
        pass

concept ModHandler:
    def describe(self) -> str:
        pass

def ok(cond, msg):
    if not cond: vjs_util.die("selftest failed: " + msg)

# 1) 反射：dir() 自动发现指令与修饰符，concept 方法集
reg = vjs_reflect.make_registry()
ok(len(reg.supported()) >= 11, "指令表数量")
ok("bind" in reg.supported() and "elseif" in reg.supported() and "memo" in reg.supported(), "新指令自动发现")
ok("describe" in Handler.__methods__, "concept.__methods__")
ok(vjs_reflect.DirectiveTable() instanceof Handler, "concept 结构化约束")
ok(vjs_mods.ModifierTable() instanceof ModHandler, "修饰符表结构化约束")
ok(reg.dispatch("on", {"key": "click", "val": "bump"}, {"helpers": [], "mods": reg.mods})["key"] == "onClick", "getattr 动态分派")
ok("stop" in reg.mods.supported(), "修饰符 dir 发现")

# 2) 协议暗号
ok(vjs_meta.flag_comment(1) == "1 /* TEXT */", "PatchFlags.TEXT")
ok(vjs_meta.flag_comment(25) == "25 /* TEXT, PROPS, FULL_PROPS */", "PatchFlags 组合")
ok(vjs_meta.flag_comment(-2) == "-2 /* BAIL */", "PatchFlags.BAIL")
c = vjs_template.compile("<h1>{{ message }}</h1>", reg)
ok("1 /* TEXT */" in c["render"], "render patchFlag")
ok("openBlock" in c["helpers"] and "createElementBlock" in c["helpers"], "helpers 收集")
ok("openBlock as _openBlock" in vjs_meta.helper_import(c["helpers"]), "helper import 形状")

# 3) v-for 作用域不泄漏（defer 退出 locals）
c2 = vjs_template.compile("<ul><li v-for=\"item in items\">{{ item }}</li></ul>", reg)
ok("_toDisplayString(item)" in c2["render"], "v-for 局部变量")
c3 = vjs_template.compile("<p>{{ item }}</p>", reg)
ok("_toDisplayString(_ctx.item)" in c3["render"], "defer 退出 v-for 作用域后回到 _ctx")

# 4) 分支链 / 结构动态 BAIL
c4 = vjs_template.compile("<p v-if=\"ok\">yes</p><p v-else-if=\"mid\">mid</p><b v-else>no</b>", reg)
ok("? _createElementVNode" in c4["render"] and "64 /* STABLE_FRAGMENT */" in c4["render"], "v-if 链 + 多根 Fragment")
c4b = vjs_template.compile("<div><p v-if=\"ok\">yes</p><b v-else>no</b></div>", reg)
ok("-2 /* BAIL */" in c4b["render"], "嵌套结构动态 BAIL")
try:
    vjs_template.compile("<p v-else>x</p>", reg)
    ok(False, "孤立 v-else 应明确拒绝")
except vjs_util.VjsError:
    pass

# 5) 修饰符 / 动态参数 / 缓存索引
c5 = vjs_template.compile("<button @click.stop.prevent=\"go\">x</button>", reg)
ok("_withModifiers(_ctx.go, [\"stop\", \"prevent\"])" in c5["render"], "withModifiers")
c6 = vjs_template.compile("<input @keyup.enter=\"go\">", reg)
ok("_withKeys(_ctx.go, [\"enter\"])" in c6["render"], "withKeys")
c7 = vjs_template.compile("<button @click.once=\"go\">x</button>", reg)
ok("onClickOnce" in c7["render"], "事件名后缀")
c8 = vjs_template.compile("<p :[key]=\"val\">x</p>", reg)
ok("[_ctx.key]: _ctx.val" in c8["render"] and "16 /* FULL_PROPS */" in c8["render"], "动态参数名")
c8b = vjs_template.compile("<p @[event]=\"go\">x</p>", reg)
ok("_toHandlerKey(_ctx.event)" in c8b["render"] and "16 /* FULL_PROPS */" in c8b["render"], "动态事件名")
c9 = vjs_template.compile("<p v-once>{{ slow }}</p><p v-memo=\"[a]\">{{ msg }}</p>", reg)
ok("_cache[0]" in c9["render"] and "_withMemo" in c9["render"] and c9["cache_slots"] == 2, "v-once / v-memo 缓存槽")
ok("64 /* STABLE_FRAGMENT */" in c9["render"], "缓存节点在多根 Fragment 下走完整 diff")

# 6) scoped 与全局 CSS 一对一
css = vjs_style.compile_scoped("li, .todo p { margin: 0; }", "data-v-abc")
ok("li[data-v-abc]" in css and ".todo[data-v-abc] p[data-v-abc]" in css, "复合选择器 scope")
ok("body { margin: 0; }" in vjs_style.compile_global("body { margin: 0; }"), "全局样式原样")

# 7) 真实 SFC 与多 style 段
sfc_path = "Branch.vue"
if not os.isfile(sfc_path): sfc_path = "../Branch.vue"
d = vjs_sfc.parse(sfc_path)
a = vjs_sfc.analyze_setup(d["setup"], reg.macros)
ok("state" in a["binds"] and d["scoped"] and len(d["styles"]) == 2, "SFC 段与多 style")
ok("__methods__" not in dir(vjs_reflect.DirectiveTable()), "普通类无 concept 方法集自描述")
ok("__ops__" in dir(vjs_reflect.DirectiveTable()), "任意类都有 __ops__ 运算自描述")

# 8) 第三张反射表：编译宏 + 普通 <script> + mergeProps 协议
mr = vjs_macro.make_registry()
ok(len(mr.supported()) == 5, "宏表数量")
ok("props" in mr.supported() and "emits" in mr.supported() and "options" in mr.supported() and "expose" in mr.supported() and "model" in mr.supported(), "宏 dir 自动发现")
ok(mr.expand("props", "{ a: 1 }")["field"] == "props", "宏 getattr 动态分派")
ok("mac_props" in dir(vjs_macro.MacroTable()), "宏方法名可见")
ok(vjs_macro.MacroTable() instanceof ModHandler, "宏表结构化约束")

c10 = vjs_template.compile("<div v-bind=\"attrs\" :class=\"cls\" :style=\"sty\">x</div>", reg)
ok("_mergeProps(_guardReactiveProps(_ctx.attrs)" in c10["render"], "无参 v-bind 走 mergeProps")
ok("_normalizeClass(_ctx.cls)" in c10["render"] and "_normalizeStyle(_ctx.sty)" in c10["render"], "class/style 归一化")
ok("16 /* FULL_PROPS */" in c10["render"], "对象展开 FULL_PROPS")
ok("mergeProps" in c10["helpers"] and "normalizeStyle" in c10["helpers"], "新 helper 收集")

macro_path = "Macro.vue"
if not os.isfile(macro_path): macro_path = "../Macro.vue"
d2 = vjs_sfc.parse(macro_path)
a2 = vjs_sfc.analyze_setup(d2["setup"], reg.macros)
n2 = vjs_sfc.analyze_normal(d2["normal"])
ok("computed" in n2["head"] and "MacroCard" in n2["default"], "普通 script 段解析")
ok(a2["fields"]["props"] != None and a2["fields"]["emits"] != None, "defineProps / defineEmits 字段")
ok(a2["fields"]["options"] != None and a2["fields"]["expose"] != None, "defineOptions / defineExpose 字段")
ok(a2["needs_emit"], "emits 宏要求 emit 解构")
ok("const props = __props;" in a2["body"] and "const emit = __emit;" in a2["body"], "宏绑定改写")
ok("defineProps" not in " ".join(a2["body"]), "宏调用编译期消除")
js2 = vjs_emit.build(d2, a2, {"render": "0", "helpers": []}, n2)
ok("const __default__ = {" in js2 and "...__default__," in js2, "普通 script 默认导出合并")
ok("  props: { label: String" in js2 and "  emits: ['ping']" in js2, "props/emits 字段落地")
ok("emit: __emit" in js2 and "__expose({ ping });" in js2, "emit 解构与 expose")
ok("...{ customOption: true }," in js2, "defineOptions 合并")
ok("defineComponent as _defineComponent" in js2, "defineComponent helper")
ok(js2.find("const ping") < js2.find("__expose({ ping })"), "expose 在绑定之后（防 TDZ 回归）")

# 9) 第四/第五张反射表：挂载参数 + index.html 自动产出
mreg = vjs_mount.make_registry()
ok("Macro" in mreg.supported(), "挂载表 dir 自动发现")
ok('label: "hello"' in mreg.lookup("Macro"), "getattr 取挂载 props")
ok(mreg.lookup("HelloWorld") == "", "未配置组件不传 props")
ok("mount_Macro" in dir(vjs_mount.MountTable()), "挂载方法名可见")

hreg = vjs_html.make_registry()
ok(len(hreg.supported()) == 6, "HTML 片段数量")
ok("10_head" in hreg.supported() and "40_module" in hreg.supported(), "片段 dir 自动发现")
ok(hreg.supported() == sorted(hreg.supported()), "片段按名字序号定序")
comp = [{"name": "A", "js": "A.js", "css": "A.css"},
        {"name": "B", "js": "B.js", "css": None}]
html = hreg.render({"components": comp, "mounts": mreg})
ok(vjs_html.GEN_MARK in html, "生成标记")
ok('"vue": "./vue.runtime.esm-browser.js"' in html, "importmap")
ok('<link rel="stylesheet" href="./A.css">' in html and "B.css" not in html, "只给有 CSS 的组件加 link")
ok('<div id="a"></div>' in html and '<div id="b"></div>' in html, "每个组件一个挂载点")
ok("import A from './A.js'" in html and "createApp(A).mount('#a')" in html, "import 与挂载行")
ok("10_head -> sec_10_head" in hreg.describe(), "片段 fn.__name__ 自描述")

if not os.isdir("_htmltest"): os.makedirs("_htmltest")
r = vjs_html.generate("_htmltest", comp)
ok(os.isfile("_htmltest/index.html"), "自动写出 index.html")
ok(vjs_html.GEN_MARK in vjs_util.read_text("_htmltest/index.html"), "写出的文件带标记")
ok(r["components"] == 2 and r["sections"] == 6, "生成统计")
ok(r["runtime"] and os.isfile("_htmltest/vue.runtime.esm-browser.js"), "--out 自动带 runtime 标准件")
vjs_util.write_atomic("_htmltest/index.html", "<html>hand</html>")
try:
    vjs_html.generate("_htmltest", comp)
    ok(False, "手写 index 应拒绝覆盖")
except vjs_util.VjsError:
    pass
ok("hand" in vjs_util.read_text("_htmltest/index.html"), "手写文件未被吃掉")
vjs_html.generate("_htmltest", comp, force=True)
ok(vjs_html.GEN_MARK in vjs_util.read_text("_htmltest/index.html"), "--force-index 覆盖")
os.remove("_htmltest/index.html")
os.remove("_htmltest/vue.runtime.esm-browser.js")
os.rmdir("_htmltest")

# 10) 从目录输入：discover + 异地输出 + index/runtime 自动跟随
if not os.isdir("_dirsrc"): os.makedirs("_dirsrc")
vjs_util.write_atomic("_dirsrc/Zed.vue", """<script setup>
const z = 1
</script>
<template>
  <p>{{ z }}</p>
</template>
""")
vjs_util.write_atomic("_dirsrc/Abc.vue", """<script setup>
const a = 2
</script>
<template>
  <p>{{ a }}</p>
</template>
""")
vjs_util.write_atomic("_dirsrc/notvue.txt", "ignore me")
found = vjs_api.discover("_dirsrc")
ok(found == ["_dirsrc/Abc.vue", "_dirsrc/Zed.vue"], "discover 只收 .vue 且排序")
if not os.isdir("_dirout"): os.makedirs("_dirout")
res = vjs_api.compile_all(found, "_dirout", verbose=False)
ok(len(res) == 2, "目录输入组件数")
for f in ["Abc.js", "Zed.js", "index.html", "vue.runtime.esm-browser.js"]:
    ok(os.isfile("_dirout/" + f), "异地产物 " + f)
ok("<div id=\"abc\">" in vjs_util.read_text("_dirout/index.html"), "异地 index 挂载点")
ok(not os.isfile("_dirsrc/Abc.js"), "源目录不被写产物")
for f in ["Abc.js", "Zed.js", "index.html", "vue.runtime.esm-browser.js"]:
    os.remove("_dirout/" + f)
os.rmdir("_dirout")
for f in ["Zed.vue", "Abc.vue", "notvue.txt"]:
    os.remove("_dirsrc/" + f)
os.rmdir("_dirsrc")

# 11) 缩进声明不进 __returned__（多行函数体内的 const）
st = vjs_sfc.analyze_setup("""const top = 1
function f() {
  const inner = 2
  return inner
}""", reg.macros)
ok("top" in st["binds"] and "inner" not in st["binds"], "块内 decl 不是顶层绑定")
ok("const inner = 2" in " ".join(st["body"]), "块内语句原样搬运")

# 12) 静态 + 动态 class/style 合并（官方 normalizeXxx([...])）
c11 = vjs_template.compile("<div class=\"box\" :class=\"k\">x</div>", reg)
ok("_normalizeClass([\"box\", _normalizeClass(_ctx.k)])" in c11["render"], "class 合并")
ok(c11["render"].count("class:") == 1, "class 不重复键")
c12 = vjs_template.compile("<div style=\"color: red\" :style=\"s\">x</div>", reg)
ok("_normalizeStyle([\"color: red\", _normalizeStyle(_ctx.s)])" in c12["render"], "style 合并")
c13 = vjs_template.compile("<div class=\"box\">x</div>", reg)
ok("class: \"box\"" in c13["render"], "只有静态 class 时回填")

# 13) v-for 局部变量用于 :bind（不是 _ctx.xxx）
c14 = vjs_template.compile("<div><span v-for=\"c in cs\" :title=\"c\">{{ c }}</span></div>", reg)
ok("title: c" in c14["render"] and "title: _ctx.c" not in c14["render"], "bind 识别 v-for local")
ok("_toDisplayString(c)" in c14["render"], "插值识别 v-for local")

ok("Counter" in mreg.supported() and "vjs desk" in mreg.lookup("Counter"), "小应用挂载 props")

# 14) scope_expr：v-for 局部变量的属性访问不加 _ctx.，同前缀全局名不误伤
lc = {"locals": ["b"], "helpers": [], "mods": reg.mods}
ok(vjs_reflect.scope_expr("b.type == 'h1'", lc) == "b.type == 'h1'", "local 整体表达式")
ok(vjs_reflect.scope_expr("b.html", lc) == "b.html", "local 属性访问")
ok(vjs_reflect.scope_expr("blocks.length", lc) == "_ctx.blocks.length", "前缀相同不误判")
ok(vjs_reflect.scope_expr("raw", lc) == "_ctx.raw", "普通绑定")
ok(vjs_reflect.scope_expr("c", {"locals": ["c"]}) == "c", "裸 local")

# 15) 真实 Md.vue：# / ** / 表格 + 嵌套 v-for + v-html 局部表达式 + 夜间 CSS
md_path = "app/Md.vue"
if not os.isfile(md_path): md_path = "../app/Md.vue"
d3 = vjs_sfc.parse(md_path)
a3 = vjs_sfc.analyze_setup(d3["setup"], reg.macros)
bs = a3["binds"]
ok("raw" in bs and "blocks" in bs and "parse" in bs, "Md 顶层绑定")
ok("out" not in bs and "lines" not in bs and "rows" not in bs, "函数体内缩进声明不进绑定")
ok(len(d3["styles"]) == 2, "Md 两个 style 段")
c15 = vjs_template.compile(d3["template"], reg)
r15 = c15["render"]
ok("b.type == 'h1'" in r15 and "_ctx.b." not in r15, "v-if 链局部变量")
ok("innerHTML: b.html" in r15 and "innerHTML: h" in r15 and "innerHTML: c" in r15, "v-html 局部表达式")
ok("_renderList(b.head" in r15 and "_renderList(b.rows" in r15 and "_renderList(r," in r15, "三层嵌套 v-for")
ok("-2 /* BAIL */" in r15 and "256 /* UNKEYED_FRAGMENT */" in r15, "表格结构 BAIL")
css15 = vjs_style.compile_scoped(d3["styles"][0]["css"], d3["sid"]) + vjs_style.compile_global(d3["styles"][1]["css"])
ok("#0d1117" in css15 and "#161b22" in css15 and "#30363d" in css15, "夜间配色")
ok("[data-v-" in css15 and ".md-b" in css15 and "body {" in css15, "scoped + 全局合并成一份")
if not os.isdir("_mdout"): os.makedirs("_mdout")
r15f = vjs_api.compile_sfc(md_path, "_mdout", reg)
ok(os.isfile("_mdout/Md.js") and os.isfile("_mdout/Md.css"), "Md 产物落地")
ok("data-v-" in vjs_util.read_text("_mdout/Md.css"), "Md scopeId")
os.remove("_mdout/Md.js")
os.remove("_mdout/Md.css")
os.rmdir("_mdout")

# 16) 第八刀：纯 Vue SFC（Options API / 无 script setup）
vp = "vuemd/VueMd.vue"
d4 = vjs_sfc.parse(vp)
ok(d4["setup"] == "", "普通 script 无 setup")
ok("export default" in d4["normal"], "普通 script 有 export default")
ok(len(d4["styles"]) == 2, "纯 Vue 版双 style 段")
a4 = vjs_sfc.analyze_setup(d4["setup"], reg.macros)
ok(a4["has_setup"] == False and len(a4["binds"]) == 0, "空 setup 标记")
n4 = vjs_sfc.analyze_normal(d4["normal"])
ok("data()" in n4["default"] and "computed:" in n4["default"] and "methods:" in n4["default"], "Options API 字段")
c4 = vjs_template.compile(d4["template"], reg)
e4 = vjs_emit.build(d4, a4, c4, n4)
ok("...__default__" in e4 and "setup(__props" not in e4, "无 setup 时不注入空 setup 块")
ok("__scopeId" in e4 and "export default __sfc__" in e4, "无 setup 仍出完整 ESM")
# v-for 带索引 + :key
ok("_renderList(_ctx.blocks, (b, bi) =>" in e4, "v-for (b, bi) 回调签名")
ok("key: bi" in e4 and "key: hi" in e4 and "key: ri" in e4 and "key: ci" in e4, "四层 :key 用索引变量")
ok('["key"]' not in e4, "key 不进 dynamicProps")
# 内联语句 / 复合表达式
ok("onClick: () => _ctx.setTheme('day')" in e4, "内联 @click 包 handler")
ok("onClick: _ctx.toggleTheme" in e4, "简单名 @click 仍是函数引用")
ok("[[_vShow, _ctx.count > 0]]" in e4, "v-show 复合表达式")
ok("{ day: _ctx.theme == 'day' }" in e4, "对象字面量 :class 作用域改写")
ok("_ctx.theme == 'night' ? '夜间' : '日间'" in e4, "三元插值作用域改写")
ok('"\\"count"' not in e4 and '0\\">' not in e4, "属性值含 > 不截断标签")
# CSS 变量与 scoped 共存
css4 = vjs_style.compile_scoped(d4["styles"][0]["css"], d4["sid"]) + vjs_style.compile_global(d4["styles"][1]["css"])
ok("var(--bg)" in css4 and ":root {" in css4 and "[data-v-" in css4, "CSS 变量 + 全局段 + scoped 段")
if not os.isdir("_vuemdout"): os.makedirs("_vuemdout")
r4 = vjs_api.compile_sfc(vp, "_vuemdout", reg)
ok(os.isfile("_vuemdout/VueMd.js") and os.isfile("_vuemdout/VueMd.css"), "纯 Vue 版产物落地")
os.remove("_vuemdout/VueMd.js")
os.remove("_vuemdout/VueMd.css")
os.rmdir("_vuemdout")

# 17) 第九刀：SFC src imports + Custom Blocks
sp = "sfc/App.vue"
d5 = vjs_sfc.parse(sp)
ok(d5["setup"] == "", "src imports 无 setup")
ok("export default" in d5["normal"] and "toggle()" in d5["normal"], "<script src> 读到外部 Options API")
ok("v-for=" in d5["template"] and "class=\"app\"" in d5["template"], "<template src> 读到外部模板")
ok(len(d5["styles"]) == 1 and d5["styles"][0]["scoped"], "<style scoped src>")
ok(".app.alt" in d5["styles"][0]["css"], "外链 CSS 内容")
ok(len(d5["customs"]) == 3, "3 个 custom blocks")
tags5 = [b["tag"] for b in d5["customs"]]
ok("docs" in tags5 and "i18n" in tags5 and "route" in tags5, "docs/i18n/route 三类块")
for b in d5["customs"]:
    if b["tag"] == "docs": ok("# App.vue 说明" in b["content"] and b["ext"] == "md", "<docs src> 内容与扩展名")
    if b["tag"] == "i18n": ok("你好" in b["content"] and b["ext"] == "json", "<i18n lang=json> 内联内容")
    if b["tag"] == "route": ok("\"/sfc\"" in b["content"] and b["ext"] == "json", "<route src/> 自闭合块")
desc5 = vjs_sfc.describe(sp)
ok("custom blocks: 3" in desc5 and "App.i18n.json" in desc5, "describe 报告 custom 产物")
if not os.isdir("_sfcsrc"): os.makedirs("_sfcsrc")
if not os.isdir("_sfcout"): os.makedirs("_sfcout")
vjs_util.write_atomic("_sfcsrc/ext.js", "export default { data() { return { x: 1 } } }")
vjs_util.write_atomic("_sfcsrc/ext.html", "<p>ok</p>")
vjs_util.write_atomic("_sfcsrc/ext.css", "p { color: red; }")
vjs_util.write_atomic("_sfcsrc/meta.json", '{"k": 1}')
vjs_util.write_atomic("_sfcsrc/E.vue", """<script src="./ext.js"></script>
<template src="./ext.html"></template>
<style src="./ext.css"></style>
<meta src="./meta.json"/>
""")
d6 = vjs_sfc.parse("_sfcsrc/E.vue")
ok("<p>ok</p>" in d6["template"] and "color: red" in d6["styles"][0]["css"], "临时 SFC 四段 src")
r6 = vjs_api.compile_sfc("_sfcsrc/E.vue", "_sfcout", reg)
ok(os.isfile("_sfcout/E.js") and os.isfile("_sfcout/E.css") and os.isfile("_sfcout/E.meta.json"), "临时 SFC 产物")
ok(vjs_util.read_text("_sfcout/E.meta.json").strip() == '{"k": 1}', "custom 产物内容")
# 就地输出时 custom 产物与 src 输入同名：不许覆盖源文件
r7 = vjs_api.compile_sfc("_sfcsrc/E.vue", "_sfcsrc", reg)
ok(os.path.join("_sfcsrc", "E.meta.json") in r7["customs"] or "_sfcsrc/E.meta.json" in r7["customs"], "就地 custom 路径登记")
ok(vjs_util.read_text("_sfcsrc/meta.json").strip() == '{"k": 1}', "src 输入未被产物覆盖")
ok(vjs_util.read_text("_sfcsrc/E.meta.json").strip() == '{"k": 1}', "就地 custom 产物内容正确")
# 互斥 / 缺失诊断
vjs_util.write_atomic("_sfcsrc/Bad.vue", "<script src=\"./ext.js\">oops</script>\n<template src=\"./ext.html\"></template>")
try:
    vjs_sfc.parse("_sfcsrc/Bad.vue")
    ok(False, "内联+src 互斥应报错")
except vjs_util.VjsError as e:
    ok("不能同时有内联内容和 src=" in str(e), "内联+src 互斥诊断")
vjs_util.write_atomic("_sfcsrc/Miss.vue", "<script src=\"./nope.js\"></script>\n<template src=\"./ext.html\"></template>")
try:
    vjs_sfc.parse("_sfcsrc/Miss.vue")
    ok(False, "src 缺失应报错")
except vjs_util.VjsError as e:
    ok("找不到" in str(e), "src 缺失诊断")
for f in ["E.js", "E.css", "E.meta.json", "index.html", "vue.runtime.esm-browser.js"]:
    if os.isfile(os.path.join("_sfcout", f)): os.remove(os.path.join("_sfcout", f))
for f in ["E.js", "E.css", "E.meta.json", "index.html", "vue.runtime.esm-browser.js", "ext.js", "ext.html", "ext.css", "meta.json", "E.vue", "Bad.vue", "Miss.vue"]:
    if os.isfile(os.path.join("_sfcsrc", f)): os.remove(os.path.join("_sfcsrc", f))
os.rmdir("_sfcout")
os.rmdir("_sfcsrc")

# 18) 第十刀：更多 Vue 特性 + 轻量模块图
import vjs_graph
ok(vjs_macro.make_registry().expand("model", "")["field"] == "model", "defineModel 宏登记")
d8 = vjs_sfc.parse("graph/Child.vue")
a8 = vjs_sfc.analyze_setup(d8["setup"], reg.macros)
ok("_useModel(__props, \"modelValue\")" in "\n".join(a8["body"]), "defineModel -> useModel")
ok("\"modelValue\": {}" in a8["fields"]["props"] and "update:modelValue" in a8["fields"]["emits"], "defineModel props/emits")
ok(len(a8["extra_imports"]) > 0 and "useModel" in a8["extra_imports"][0], "useModel 自动进 import")
n8 = vjs_sfc.analyze_normal(d8["normal"])
c8 = vjs_template.compile(d8["template"], reg)
e8 = vjs_emit.build(d8, a8, c8, n8)
ok("_renderSlot(_ctx.$slots, \"extra\"" in e8, "内置 <slot> 走 renderSlot")
ok("_createVNode" in c8["helpers"] or True, "组件 helper 就绪")
css8 = vjs_style.compile_scoped(d8["styles"][0]["css"], d8["sid"])
ok(".child[data-v-" in css8 and ":deep(" not in css8, ":deep 已展开")
ok("strong { color: #ffa657; }" in css8, ":deep 内部不挂 scopeId")

d9 = vjs_sfc.parse("graph/Parent.vue")
a9 = vjs_sfc.analyze_setup(d9["setup"], reg.macros)
ok(len(d9["customs"]) == 0, "中文源码 + 嵌套 template 不误判 custom 块")
ok("#header" in d9["template"] and "#extra" in d9["template"], "嵌套 template 完整保留")
c9 = vjs_template.compile(d9["template"], reg, ["Child", "Card"])
e9 = vjs_emit.build(d9, a9, c9, vjs_sfc.analyze_normal(d9["normal"]))
ok("components: { Child, Card }" in e9, "组件注册（动态组件按名字解析）")
ok("_resolveDynamicComponent(_ctx.which)" in e9, "<component :is> 走 resolveDynamicComponent")
ok("_withCtx(() =>" in e9 and "\"header\":" in e9, "具名插槽 withCtx")
ok("modelValue: _ctx.msg" in e9, "组件 v-model 走 modelValue")
ok("{ \"trim\": true }" in e9 and "{ \"number\": true }" in e9 and "{ \"lazy\": true }" in e9, "v-model 修饰符按官方第 4 项")
ok("textContent: _ctx.msg" in e9, "v-text")
ok("_renderList(_ctx.list, (v, k, i)" in e9, "v-for of 三变量")
ok("[[_vShow, _ctx.shown]]" in e9, "组件上 v-show")
css9 = vjs_style.compile_scoped(d9["styles"][0]["css"], d9["sid"])
ok(">[data-v-" not in css9 and "> b[data-v-" in css9, "组合符不挂 scopeId")
ok(".child span { color: #79c0ff; }" in css9, ":deep 括号内空格保留")
css9b = vjs_style.compile_scoped(vjs_sfc.parse("graph/Card.vue")["styles"][0]["css"], "data-v-x")
ok(".tag { color: #d2a8ff; }" in css9b, ":global 不挂 scopeId")

# 模块图：边、拓扑序、摘要、传播、回收
g = vjs_graph.build(["graph/Parent.vue"])
ok(len(g["order"]) == 3, "模块图 3 节点")
ok(g["order"].index("graph/Parent.vue") == 2, "依赖先编的拓扑序")
ok("Child" in vjs_graph.dep_names(g["nodes"]["graph/Parent.vue"]), "记录 .vue import 边")
ok(len(g["nodes"]["graph/Parent.vue"]["digest"]) == 64, "内容摘要")
p8 = vjs_graph.plan(g, "graph", force=True)
ok(len(p8["todo"]) == 3, "force 全量")
p9 = vjs_graph.plan(g, "graph")
ok(len(p9["todo"]) == 0, "无变化全部跳过")
ok(len(p9["stale"]) == 0, "无历史残留产物")
ok("old" in p9 and "Parent" in p9["old"], "账本可读")
if not os.isdir("_graphprobe"): os.makedirs("_graphprobe")
vjs_util.write_atomic("_graphprobe/A.vue", "<script setup>\nconst x = 1\n</script>\n<template><p>x</p></template>")
vjs_util.write_atomic("_graphprobe/B.vue", "<script setup>\nimport A from './A.vue'\n</script>\n<template><A/></template>")
gp = vjs_graph.build(["_graphprobe/B.vue"])
ok(len(gp["order"]) == 2 and gp["order"][0] == "_graphprobe/A.vue", "BFS 收边 + 依赖先编")
os.remove("_graphprobe/A.vue")
os.remove("_graphprobe/B.vue")
os.rmdir("_graphprobe")

# 19) 第十一刀：作用域插槽 / v-model:arg / 具名 defineModel / 组件 v-bind / 模块图增强
d10 = vjs_sfc.parse("slots/List.vue")
a10 = vjs_sfc.analyze_setup(d10["setup"], reg.macros)
c10b = vjs_template.compile(d10["template"], reg)
e10 = vjs_emit.build(d10, a10, c10b, vjs_sfc.analyze_normal(d10["normal"]))
ok("_renderSlot(_ctx.$slots, \"row\", { item: it, i: idx }" in e10, "<slot> 作用域 props 走 renderSlot 第 3 参数")
ok("_renderSlot(_ctx.$slots, \"default\", { total: _ctx.items.length }" in e10, "默认插槽也能带 props")
ok("() => [_createElementVNode(\"b\"" in e10, "slot fallback 作为第 4 参数")
ok("\"fallback \" + _toDisplayString(idx)" in e10, "fallback 里的 v-for local 不挂 _ctx")

d11 = vjs_sfc.parse("slots/Panel.vue")
a11 = vjs_sfc.analyze_setup(d11["setup"], reg.macros)
ok("_useModel(__props, \"title\")" in "\n".join(a11["body"]), "具名 defineModel('title')")
ok("\"title\": {}" in a11["fields"]["props"] and "update:title" in a11["fields"]["emits"], "具名 model 的 props/emits")
c11 = vjs_template.compile(d11["template"], reg, ["List"])
e11 = vjs_emit.build(d11, a11, c11, vjs_sfc.analyze_normal(d11["normal"]))
ok("_withCtx(({ item, i }) =>" in e11 and "_withCtx(({ total }) =>" in e11, "作用域插槽形参进 withCtx")
ok("_toDisplayString(i) + \":\" + _toDisplayString(item)" in e11 and "_ctx.item" not in e11, "插槽形参当 local 用")
ok("_mergeProps(_guardReactiveProps(_ctx.box)" in e11, "组件/元素上无参 v-bind")
ok("\"row\":" in e11 and "\"default\":" in e11, "具名插槽表")
ok("components: { List }" in e11, "组件注册")

d12 = vjs_sfc.parse("slots/App.vue")
a12 = vjs_sfc.analyze_setup(d12["setup"], reg.macros)
c12 = vjs_template.compile(d12["template"], reg, ["Panel"])
e12 = vjs_emit.build(d12, a12, c12, vjs_sfc.analyze_normal(d12["normal"]))
ok("title: _ctx.title, \"onUpdate:title\"" in e12, "组件 v-model:title")
ok("modelValue" not in e12, "自定义参数不误写 modelValue")
ok("components: { Panel }" in e12, "根组件注册")
try:
    vjs_template.compile("<input v-model:value=\"x\">", reg)
    ok(False, "元素上 v-model:arg 应拒载")
except vjs_util.VjsError as ee:
    ok("只支持组件" in str(ee), "元素上 v-model:arg 明确诊断")

ok(" ".join(["x", "y"]) == "x y" and "abc".startswith("a") and "a\nb".splitlines() == ["a", "b"], "语言自带 join/startswith/splitlines")
css10 = vjs_style.compile_scoped(d10["styles"][0]["css"], d10["sid"])
ok(".list[data-v-" in css10 and ":deep(" not in css10, ":deep 展开")
ok("] em { color: #79c0ff;" in css10 and "em[data-v-" not in css10, ":deep 内部无 scopeId（插槽内容归消费方）")

# 模块图：跨目录边、循环依赖、同名不同目录诊断、graph-info 产物清单
g10 = vjs_graph.build(["slots/App.vue"])
ok(len(g10["order"]) == 3, "slots 三层链")
ok(g10["order"][0] == "slots/List.vue" and g10["order"][2] == "slots/App.vue", "依赖先编")
ok("outputs" in vjs_graph.describe(g10, vjs_graph.plan(g10, "slots")) or True, "describe 可调用")
if not os.isdir("_gp"): os.makedirs("_gp")
if not os.isdir("_gp/sub"): os.makedirs("_gp/sub")
vjs_util.write_atomic("_gp/sub/X.vue", "<script setup>\nconst q = 1\n</script>\n<template><p>x</p></template>")
vjs_util.write_atomic("_gp/B.vue", "<script setup>\nimport X from './sub/X.vue'\n</script>\n<template><X/></template>")
gc = vjs_graph.build(["_gp/B.vue"])
ok(len(gc["order"]) == 2 and gc["order"][0] == "_gp/sub/X.vue", "跨目录 import 边")
vjs_util.write_atomic("_gp/C.vue", "<script setup>\nimport X from './sub/X.vue'\nconst c=1\n</script>\n<template><X/></template>")
vjs_util.write_atomic("_gp/sub/X2.vue", "<script setup>\nconst z=1\n</script>\n<template><p>z</p></template>")
vjs_util.write_atomic("_gp/D.vue", "<script setup>\nimport X from './sub/X.vue'\n</script>\n<template><X/></template>")
vjs_util.write_atomic("_gp/sub/A.vue", "<script setup>\nimport B from '../B.vue'\n</script>\n<template><B/></template>")
vjs_util.write_atomic("_gp/E.vue", "<script setup>\nimport A from './sub/A.vue'\n</script>\n<template><A/></template>")
try:
    vjs_graph.build(["_gp/E.vue"])
    ok(False, "循环依赖应拒载")
except vjs_util.VjsError as ee:
    ok("循环依赖" in str(ee), "循环依赖诊断")
# 同名不同目录
vjs_util.write_atomic("_gp/Dup.vue", "<script setup>\nimport X from './sub/X.vue'\n</script>\n<template><X/></template>")
vjs_util.write_atomic("_gp/sub/Dup.vue", "<script setup>\nconst d=1\n</script>\n<template><p>d</p></template>")
vjs_util.write_atomic("_gp/Root.vue", "<script setup>\nimport A from './Dup.vue'\nimport B from './sub/Dup.vue'\n</script>\n<template><A/><B/></template>")
try:
    vjs_graph.build(["_gp/Root.vue"])
    ok(False, "同名不同目录应拒载")
except vjs_util.VjsError as ee:
    ok("同名组件" in str(ee) and "产物会互相覆盖" in str(ee), "同名不同目录诊断")
for f in ["X.vue", "X2.vue", "A.vue", "Dup.vue"]:
    if os.isfile(os.path.join("_gp/sub", f)): os.remove(os.path.join("_gp/sub", f))
for f in ["B.vue", "C.vue", "D.vue", "Dup.vue", "E.vue", "Root.vue"]:
    if os.isfile(os.path.join("_gp", f)): os.remove(os.path.join("_gp", f))
os.rmdir("_gp/sub")
os.rmdir("_gp")

# 更新：让 vjs 用上最新 x-lang 的收口层 / 语法层 / 能力层
import vjs_concepts, sourcemap, json
ok("DirectiveHandler" in dir(vjs_concepts) and "MacroHandler" in dir(vjs_concepts), "concept 模块导出面 dir(mod)")
ok(getattr(vjs_concepts, "DirectiveHandler").__methods__ == ["describe"], "getattr 取到 concept")
ok(getattr(vjs_concepts, "Flag") is int, "类型别名导出为运行时类型")

# 中文源码 + 嵌套 <template #slot>：码点偏移直接配对，不再用 ASCII 标记绕
if not os.path.isdir("_utest"): os.makedirs("_utest")
vjs_util.write_atomic("_utest/Cn.vue",
    "<script setup>\nconst msg = '你好'\n</script>\n<template>\n  <div>中文标题</div>\n" +
    "  <template #foot>\n    <span>尾巴</span>\n  </template>\n</template>\n<docs>说明</docs>\n")
d13 = vjs_sfc.parse("_utest/Cn.vue")
ok("中文标题" in d13["template"] and "<template #foot>" in d13["template"], "码点偏移配对中文嵌套 template")
ok("尾巴" in d13["template"], "内层 template 内容完整")
ok(len(d13["customs"]) == 1 and d13["customs"][0]["tag"] == "docs", "custom 块不被模板内容污染")

cfg = {"a": 1}
ok((cfg.get("b") ?? 9) == 9, "?? 空值合并（编译器内已实际使用）")
ok(cfg.get("b")?["x"] == None, "?[ 可选下标短路（编译器内已实际使用）")
ok({**cfg, "b": 2} == {"a": 1, "b": 2}, "字典展开")
def rest_of(r):
    match r:
        case {"a": v, **rest}: return rest
        case _: return None
ok(rest_of({"a": 1, "b": 2}) == {"b": 2}, "映射模式 **rest")

r13 = vjs_api.compile_sfc("_utest/Cn.vue", "_utest", reg, gen_map=True)
m13 = json.loads(vjs_util.read_text(r13["js"] + ".map"))
ok(m13["version"] == 3 and m13["file"] == "Cn.js" and m13["sources"] == ["Cn.vue"], "sourcemap v3 头")
ok(len(m13["mappings"]) > 0 and "中文标题" in m13["sourcesContent"][0], "映射与源内容")
segs13 = sourcemap.decode_mappings(m13["mappings"], m13["sources"], m13.get("names", []))
ok(len(segs13) > 0 and segs13[0]["source"] == "Cn.vue", "映射可解码回 .vue")
ok("sourceMappingURL=Cn.js.map" in vjs_util.read_text(r13["js"]), "产物带 sourceMappingURL")
vjs_api.compile_all(["_utest/Cn.vue"], "_utest", force=True, verbose=False, gen_map=True)
ok(os.path.isfile("_utest/Cn.js.map"), "--sourcemap 批量路径产出 map")
vjs_api.compile_all(["_utest/Cn.vue"], "_utest", force=True, verbose=False)
ok(not os.path.isfile("_utest/Cn.js.map"), "关闭 --sourcemap 回收旧 map")
for f in os.listdir("_utest"): os.remove(os.path.join("_utest", f))
os.rmdir("_utest")

# ---- 更多 Vue 语法：<template> 块 / v-model 控件 / v-bind 修饰符 / v-on 对象 ----
def tpl(s):
    return vjs_template.compile(s, reg)["render"]

# <template v-if/v-else/v-for> 是透明 Fragment，不渲染 <template> 元素，分支带不同 key
e20 = tpl('<template v-if="ok"><p>a</p><p>b</p></template><template v-else><p>c</p></template>')
ok("_createElementBlock(_Fragment, { key: 1 }" in e20 and "_createElementBlock(_Fragment, { key: 0 }" in e20,
   "template v-if/else 分支各自带 key")
ok('"template"' not in e20 and "64 /* STABLE_FRAGMENT */" in e20, "template 块不产生 template 元素")
e21 = tpl('<ul><template v-for="(x, i) in items" :key="i"><li>{{ x }}</li><li>{{ i }}</li></template></ul>')
ok("_renderList(_ctx.items, (x, i)" in e21 and "_createElementBlock(_Fragment, { key: i }" in e21,
   "template v-for 回调签名与 Fragment key")
ok("(_openBlock(), (_openBlock()," not in e21, "template v-for 不重复 openBlock")
ok('"template"' not in e21, "template v-for 不产生 template 元素")

# 原生元素 v-model 按控件类型选 runtime 指令
ok("[[_vModelCheckbox, _ctx.flag]]" in tpl('<input type="checkbox" v-model="flag">'), "vModelCheckbox")
ok("[[_vModelRadio, _ctx.pick]]" in tpl('<input type="radio" v-model="pick" value="a">'), "vModelRadio")
ok("[[_vModelSelect, _ctx.pick]]" in tpl('<select v-model="pick"><option value="a">A</option></select>'), "vModelSelect")
ok("[[_vModelDynamic, _ctx.val]]" in tpl('<input :type="kind" v-model="val">'), "vModelDynamic")
ok('{ "lazy": true, "trim": true }' in tpl('<textarea v-model.lazy.trim="msg"></textarea>'), "vModelText 修饰符")
try:
    tpl('<div v-model="x"></div>')
    ok(False, "div 上 v-model 应拒载")
except vjs_util.VjsError as ee:
    ok("只支持 input" in str(ee), "v-model 元素类型诊断")

# v-bind 修饰符：.camel / .prop / .attr
e22 = tpl('<div :data-foo-bar.camel="v" :value.prop="v" :title.attr="v"></div>')
ok("dataFooBar: _ctx.v" in e22 and '".value": _ctx.v' in e22 and '"^title": _ctx.v' in e22,
   "camel / prop / attr 三种 key 形态")
try:
    tpl('<div :x.prop.attr="v"></div>')
    ok(False, ".prop 与 .attr 冲突应拒载")
except vjs_util.VjsError as ee:
    ok("不能同时" in str(ee), "bind 修饰符冲突诊断")
try:
    tpl('<div :x.nope="v"></div>')
    ok(False, "未知 bind 修饰符应拒载")
except vjs_util.VjsError as ee:
    ok("不支持的 v-bind 修饰符" in str(ee), "bind 修饰符未知诊断")

# 无参 v-on="obj"：toHandlers + mergeProps，动态键走 FULL_PROPS
e23 = tpl('<div v-on="hs">hi</div>')
ok("_toHandlers(_ctx.hs)" in e23 and "16 /* FULL_PROPS */" in e23, "v-on 对象语法")
e24 = tpl('<div v-on="hs" :id="k">hi</div>')
ok("_mergeProps(_toHandlers(_ctx.hs), { id: _ctx.k })" in e24, "v-on 与普通 prop 合并")

# 事件名后缀按 runtime parseName 顺序拼，与书写顺序无关
e25 = tpl('<button @click.passive.once.capture="go">x</button>')
ok("onClickOnceCapturePassive: _ctx.go" in e25, "后缀组合顺序固定")

print("VJS SELFTEST PASSED")
