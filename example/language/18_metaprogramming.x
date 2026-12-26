# 18 元编程：ast / tokenize / compile / exec / eval / locals / globals
import ast
import tokenize

src = "def add(a, b):\n    return a + b\n"
tree = ast.parse(src)
assert tree != None
dumped = ast.dump(tree)
assert "add" in dumped

toks = tokenize.tokenize(src)
assert len(toks) > 0

code = compile("1 + 2 * 3", "<demo>", "eval")
assert eval("1 + 2 * 3") == 7
assert eval(code) == 7

ns = {"base": 10}
exec(compile("def twice(x): return x * 2\nresult = twice(base)", "<exec>", "exec"), ns)
assert ns["result"] == 20
print("18_metaprogramming OK")
