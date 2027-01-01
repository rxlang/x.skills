# 标准库：peg 可组合语法（错误边界 / grammar 一等值 / 符号 / 缩进 / 增量重解析）
import peg
import ast

ident = peg.regex("[A-Za-z_][A-Za-z0-9_]*")
num = peg.regex("[0-9]+")
stmt = peg.label("语句", peg.seq(peg.token("let"), ident, peg.token("="), num))

# 1) 错误边界：最远失败点 + 完整期望集合 + 每条期望的区间
rep = peg.parse_report(peg.seq(stmt, peg.eof()), "let = 1", filename="demo.x")
assert rep["ok"] == False
e = rep["errors"][0]
assert e["expected"][0]["text"] == "语句"
assert e["line"] == 1 and e["col"] == 4 and e["offset"] == 3 and e["end_offset"] > 3

# 2) grammar 一等值：继承 / 单条覆盖 / 按域挂载
base = peg.grammar("Lang", {"start": peg.named("stmt"), "stmt": stmt})
ext = peg.extend(base, {"num": peg.map(num, lambda s: int(s))})
assert ext.names() == ["start", "stmt", "num"]
ov = peg.override(base, "stmt", peg.seq(peg.token("let"), peg.regex("\\s+"), peg.token("x"), peg.regex("\\s*=\\s*"), num))
assert ov.parse("let x = 7") is not None and ov.name == "Lang"
sub = peg.scoped(ext, "tpl", peg.grammar("Sub", {"start": peg.named("stmt")}))
assert "tpl" in sub.names() and "tpl.start" in sub.names()
merged = peg.compose(base, {"stmt": ov.rule("stmt")})
assert merged.parse("let x = 1") is not None

# 3) 符号原语：parse 期绑 symbol id，字段里是字典（id/name/refs）
decl = peg.scope(peg.node("Decl", {"name": peg.declare(ident), "use": peg.optional(peg.resolve(ident))}))
n = peg.parse(decl, "x")
assert n.name["name"] == "x" and n.name["resolved"] == True and n.name["id"] >= 0
miss = peg.parse_report(peg.resolve(ident, required=True), "y")
assert miss["ok"] == False and "声明的名字 'y'" in miss["errors"][0]["message"]

# 4) 缩进词法层：块 / 行
ws = peg.regex("[ \t]+")
item = peg.map(peg.seq(ident, peg.line()), lambda x: x[0])
block = peg.seq(peg.indent(), ws, item, peg.literal("\n"), peg.indent(), ws, item,
                peg.literal("\n"), peg.dedent(), ws, item, peg.eof())
tree = peg.parse(block, "  a\n    b\n  c")
assert tree[0] == 2 and tree[2] == "a" and tree[6] == "b" and tree[10] == "c"

# 5) 左递归 + packrat memo：回溯重放命中缓存，语义动作不重复执行
atom = peg.choice(peg.ref(lambda: expr), num)
term = peg.map(peg.seq(atom, peg.many(peg.seq(peg.literal("*"), atom))), lambda x: x[0])
expr = peg.map(peg.seq(term, peg.many(peg.seq(peg.literal("+"), term))), lambda x: x[0])
assert peg.parse(expr, "1+2+3") is not None

cnt = [0]
def bump(v):
    cnt[0] = cnt[0] + 1
    return v
a = peg.map(peg.seq(ident, peg.literal("!")), lambda x: bump(x[0]))
r = peg.choice(peg.seq(a, peg.literal("z")), a)
assert peg.parse(r, "x!") == "x" and cnt[0] == 1

# 6) 增量重解析：只重算受影响区间，结果与全量一致
prog = peg.seq(peg.many(peg.seq(ident, peg.token("="), num, peg.optional(peg.literal(";")))), peg.eof())
st = peg.state(prog, "a=1;b=2;c=3;d=4")
st2 = st.update("a=1;b=2;c=9;d=4")
assert st2.ok and st2.reused > 0 and st2.reused_until == 10
fresh = peg.state(prog, "a=1;b=2;c=9;d=4")
assert peg.parse_report(prog, "a=1;b=2;c=9;d=4")["ok"] == st2.ok
assert len(st2.value) == len(fresh.value)

# 7) 统一位置账本：UTF-8 中文的多行位置（节点/诊断同口径）
cn = peg.parse_report(peg.seq(peg.literal("注"), peg.literal("\n"), peg.literal("中"), peg.literal("文")),
                      "注\n文", filename="cn.x")
ce = cn["errors"][0]
assert ce["line"] == 2 and ce["col"] == 1 and ce["offset"] == 2
assert ce["byte_start"] == 4 and ce["byte_end"] == 7 and ce["expected"][0]["text"] == "'中'"
print("19_peg_composable OK")
