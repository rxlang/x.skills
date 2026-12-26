# advanced-features/peg_calc.x — 用 peg 解析组合子写一个四则运算求值器
import peg

ws = peg.regex("\\s*")
num = peg.map(peg.regex("[0-9]+"), lambda s: int(s))
add_op = peg.map(peg.seq(ws, peg.choice(peg.lit("+"), peg.lit("-")), ws), lambda x: x[1])
mul_op = peg.map(peg.seq(ws, peg.choice(peg.lit("*"), peg.lit("/")), ws), lambda x: x[1])

def eval_tail(init, ops):
    acc = init
    for op, rhs in ops:
        if op == "+": acc = acc + rhs
        else: acc = acc - rhs
    return acc

def eval_mul(init, ops):
    acc = init
    for op, rhs in ops:
        if op == "*": acc = acc * rhs
        else: acc = acc // rhs
    return acc

def expr_rule():
    return peg.map(
        peg.seq(term_rule(), peg.many(peg.seq(add_op, term_rule()))),
        lambda pair: eval_tail(pair[0], pair[1]))

def term_rule():
    return peg.map(
        peg.seq(num, peg.many(peg.seq(mul_op, num))),
        lambda pair: eval_mul(pair[0], pair[1]))

rule = peg.seq(ws, peg.ref(expr_rule), ws, peg.eof())
assert peg.parse(rule, "1+2")[1] == 3
assert peg.parse(rule, "20 - 3 * 4")[1] == 8
assert peg.parse(rule, "7 + 8 * 2 - 6 / 3")[1] == 21
print("peg_calc OK")
