# vjs_emit.x — 产物组装：一个 .vue 只出一份 ESM（+ 可选一份 CSS）
# 与官方 compileScript 形态对齐：_defineComponent(__default__ + 宏字段 + setup)
import vjs_util, vjs_meta

TMPL = """@HELPER_IMPORT@@MODULE_HEAD@@DEFAULT_DECL@
const __sfc__ = _defineComponent({
@DEFAULT_SPREAD@@OPTIONS_SPREAD@  __name: @NAME@,
@SCOPE@@FIELDS@@SETUP_BLOCK@});

function render(_ctx, _cache) {
  return @RENDER@
}
__sfc__.render = render;
export default __sfc__;
"""

def build(sfc, setup_info, compiled, normal_info):
    if "defineComponent" not in compiled["helpers"]:
        compiled["helpers"].append("defineComponent")
    body = "\n".join([vjs_util.indent(l, 4) for l in setup_info["body"]])
    head = normal_info["head"]
    if head != "": head = head + "\n"
    if len(setup_info["imports"]) > 0:
        head = head + "\n".join(setup_info["imports"]) + "\n"
    if len(setup_info["extra_imports"]) > 0:
        head = head + "\n".join(setup_info["extra_imports"]) + "\n"
    head = vjs_util.rewrite_vue_imports(head)
    default = normal_info["default"]
    decl = ""
    spread = ""
    if default != "":
        dlines = [l.strip() for l in default.split("\n") if l.strip() != ""]
        decl = "const __default__ = {\n" + vjs_util.indent("\n".join(dlines), 2) + "\n};\n\n"
        spread = "  ...__default__,\n"
    options = setup_info["fields"]["options"]
    opt_spread = ""
    if options != None: opt_spread = "  ..." + options + ",\n"
    fields = ""
    if setup_info["fields"]["props"] != None:
        fields = fields + "  props: " + setup_info["fields"]["props"] + ",\n"
    if setup_info["fields"]["emits"] != None:
        fields = fields + "  emits: " + setup_info["fields"]["emits"] + ",\n"
    if "components" in compiled and len(compiled["components"]) > 0:
        fields = fields + "  components: { " + ", ".join(compiled["components"]) + " },\n"
    scope = ""
    if sfc["scoped"]: scope = "  __scopeId: " + vjs_util.js_quote(sfc["sid"]) + ",\n"
    emit_binding = ""
    if setup_info["needs_emit"]: emit_binding = ", emit: __emit"
    expose = setup_info["fields"]["expose"]
    expose_call = "__expose();"
    if expose != None: expose_call = "__expose(" + expose + ");"
    js = TMPL
    js = js.replace("@HELPER_IMPORT@", vjs_meta.helper_import(compiled["helpers"]))
    js = js.replace("@MODULE_HEAD@", head)
    js = js.replace("@DEFAULT_DECL@", decl)
    js = js.replace("@DEFAULT_SPREAD@", spread)
    js = js.replace("@OPTIONS_SPREAD@", opt_spread)
    js = js.replace("@NAME@", vjs_util.js_quote(sfc["name"]))
    js = js.replace("@SCOPE@", scope)
    js = js.replace("@FIELDS@", fields)
    setup_block = ""
    if setup_info["has_setup"]:
        setup_block = "  setup(__props, { expose: __expose" + emit_binding + " }) {\n" + \
                      body + "\n    " + expose_call + "\n" + \
                      "    const __returned__ = { " + ", ".join(setup_info["binds"]) + " };\n" + \
                      "    return __returned__;\n  }\n"
    js = js.replace("@SETUP_BLOCK@", setup_block)
    js = js.replace("@RENDER@", compiled["render"])
    return js
