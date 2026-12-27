# cases/08_expression_eval.x — 递归下降表达式求值器（词法 + 语法 + 异常）
import re

def tokenize(src):
    toks = []
    for m in re.finditer(r"\d+|[+\-*/()]", src):
        toks.append(m.group(0))
    return toks

class Parser:
    def __init__(self, toks):
        self.toks = toks
        self.pos = 0
    def peek(self):
        return self.toks[self.pos] if self.pos < len(self.toks) else None
    def eat(self):
        t = self.peek()
        self.pos += 1
        return t
    def expr(self):
        v = self.term()
        while self.peek() in ["+", "-"]:
            op = self.eat()
            rhs = self.term()
            v = v + rhs if op == "+" else v - rhs
        return v
    def term(self):
        v = self.factor()
        while self.peek() in ["*", "/"]:
            op = self.eat()
            rhs = self.factor()
            if op == "/" and rhs == 0:
                raise ZeroDivisionError("除零")
            v = v * rhs if op == "*" else v / rhs
        return v
    def factor(self):
        t = self.eat()
        if t == "(":
            v = self.expr()
            if self.eat() != ")":
                raise ValueError("缺少右括号")
            return v
        return int(t)

def evaluate(src):
    p = Parser(tokenize(src))
    v = p.expr()
    if p.peek() != None:
        raise ValueError("多余 token")
    return v

assert evaluate("1 + 2 * 3") == 7
assert evaluate("(1 + 2) * 3") == 9
assert evaluate("10 - 4 / 2") == 8
try:
    evaluate("1 / 0")
    assert False
except ZeroDivisionError:
    pass
print("08_expression_eval OK")
