# 12 面向对象进阶：concept / implements / enum / 动态建类 / boxing 子类
concept Drawable:
    def draw(self):
        pass

class Circle(Drawable):
    def __init__(self, r): self.r = r
    def draw(self): return "circle"

assert isinstance(Circle(2), Drawable) and Circle(2) instanceof Drawable

enum Color:
    RED = 1
    GREEN = 2
    BLUE = 3
assert Color.RED == 1

# type(name, bases, dict) 动态建类
def hello(self): return "hi " + self.name
Dyn = type("Dyn", (), {"hello": hello, "name": "x"})
assert Dyn().hello() == "hi x"

# boxing 子类：继承 Integer 自动拆箱参与运算
class Box(Integer):
    def __init__(self, v): self.value = v
assert Box(7) + 1 == 8 and isinstance(Box(7), Integer)
assert Box(7).bit_length() == 3
print("12_oop_advanced OK")
