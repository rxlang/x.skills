# 18 ast 统一诊断出口：ast.line_col / diagnostic / fail + 自定义 grammar
#
# 格式与内置语法 / peg.parse 一致：
#   SyntaxError: file:line:col: 期望 X（行 l 列 c，偏移 a..b）
# 行列 1-based，偏移为 0-based 码点偏移（与 peg 节点 start/end 同口径）。
import ast
import peg
import re

# line_col：0-based 码点偏移 -> {"line", "col", "offset"}
lc = ast.line_col("let x = 1 +\n", 10)
assert lc["line"] == 1 and lc["col"] == 11 and lc["offset"] == 10
cn = ast.line_col("注: 42", 2)
assert cn["line"] == 1 and cn["col"] == 3 and cn["offset"] == 2   # 中文按码点计列

# diagnostic 生成诊断串（不抛出）；fail 以同格式抛出
msg = ast.diagnostic("var x", 0, "关键字 let", "demo.dsl", 3)
assert msg == "SyntaxError: demo.dsl:1:1: 期望 关键字 let（行 1 列 1，偏移 0..3）"
caught = None
try:
    ast.fail("var x", 0, "关键字 let", "demo.dsl", 3)
except Exception as e:
    caught = str(e)
assert caught == msg

# 自定义 grammar：拒载信息统一走 ast.fail，无需各自发明报错体例
ident = peg.regex("[A-Za-z_][A-Za-z0-9_]*")
let_rule = peg.node("Let", {
    "name": peg.map(peg.seq(peg.token("let"), peg.regex("[ \\t]+"), ident), lambda x: x[2])
})

def parse_let(src, filename):
    if not src.startswith("let "):
        ast.fail(src, 0, "关键字 let", filename, 3)
    rest = src[4:]
    if len(rest) == 0:
        ast.fail(src, len(src), "变量名", filename, 1)
    if re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", rest) == None:
        ast.fail(src, 4, "ASCII 标识符", filename, max(1, len(rest)))
    return peg.parse(let_rule, src, filename)

node = ast.parse("let total", "m.dsl", grammar=parse_let)
assert node.type == "Let" and node.name == "total"

ast.register_grammar("letlang", parse_let)
assert "letlang" in ast.grammars()
node2 = ast.parse("let count", "m.dsl", grammar="letlang")
assert node2.name == "count"

# 自定义语法的错误同样是标准格式，带文件名 / 行列 / 期望 / 码点偏移
bad = None
try:
    ast.parse("let 中", "m.dsl", grammar="letlang")
except Exception as e:
    bad = str(e)
assert bad == "SyntaxError: m.dsl:1:5: 期望 ASCII 标识符（行 1 列 5，偏移 4..5）"
assert bad.startswith("SyntaxError")

# peg.parse 的失败格式与上面一致（同一套诊断口径）
pegErr = None
try:
    peg.parse(peg.seq(peg.literal("ok"), peg.literal("!")), "ok?", "bad.x")
except Exception as e:
    pegErr = str(e)
assert pegErr != None and "SyntaxError: bad.x:1:3" in pegErr and "期望" in pegErr

print("18_ast_diagnostics OK")
