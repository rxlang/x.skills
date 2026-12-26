# 标准库：ast / tokenize + compile / exec / eval
import ast
import tokenize

tree = ast.parse("x = 1 + 2")
assert ast.dump(tree).find("BinOp") >= 0
nodes = []
class Collector(ast.NodeVisitor):
    def visit_Name(self, node):
        nodes.append(node.id)
        self.generic_visit(node)
Collector().visit(tree)
assert "x" in nodes

toks = tokenize.tokenize("a = 1")
assert len(toks) > 0
code = compile("sum(range(5))", "<m>", "eval")
assert eval(code) == 10
ns = {}
exec(compile("v = 40 + 2", "<m>", "exec"), ns)
assert ns["v"] == 42
print("08_ast_tokenize_meta OK")
