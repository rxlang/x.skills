# 标准库：peg（解析组合子）与 quote（准引用 / codegen）
import peg
import quote
import ast

ident = peg.regex("[A-Za-z_][A-Za-z0-9_]*")
num = peg.regex("[0-9]+")
call = peg.node("Call", {"callee": ident, "arg": peg.map(peg.seq(peg.regex("\\s+"), num), lambda x: x[1])})
n = peg.parse(call, "foo 42", filename="mini.x")
assert n.line == 1 and n.col == 1 and n.text == "foo 42"
assert "\"Call\"" in ast.dump(n) and "\"foo\"" in ast.dump(n)

frag = quote.template("function @{name:ident}(x) { return @{body}; }", {"name": "add", "body": 1 + 2})
assert frag.text == "function add(x) { return 3; }" and frag.lang == "js"
sc = quote.Scope()
assert sc.fresh("tmp") != sc.fresh("tmp")
print("09_peg_quote OK")
