# 结构化类型类：不 implements 也能吃组合子
class Box:
    def __init__(self, v): self.v = v
    def map(self, f): return Box(f(self.v))
    def ap(self, other): return Box(self.v(other.v))
    def bind(self, f): return f(self.v)
    def then(self, f): return f()
    def __repr__(self): return "Box(" + str(self.v) + ")"

box = Box(3)
print("fmap:", fmap(lambda x: x * 2, box))
print("bind:", bind(box, lambda x: Box(x + 1)))
print("ap:", ap(Box(lambda x: x + 7), Box(60)))
print("Monad.then_:", Monad.then_(box, lambda: "done"))
print("isinstance(box, Monad) 需要 implements:", isinstance(box, Monad))
print("管道 + fmap:", box |> (lambda z: fmap(lambda x: x * 10, z)))
