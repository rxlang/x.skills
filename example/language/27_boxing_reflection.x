# 27 装箱与反射边界：标量方法转发、自定义运算优先、自描述属性
assert Integer(5).bit_length() == 3

# 装箱子类的自定义运算优先于自动拆箱
class MyBox(Integer):
    def __add__(self, other):
        return 999
assert isinstance(MyBox(7), Integer)
assert MyBox(1) + 2 == 999
assert issubclass(MyBox, Integer)

# concept 自描述：你接受哪些方法
concept Greeter:
    def greet(self): pass
assert Greeter.__methods__ == ["greet"]
assert "__methods__" in dir(Greeter)

# 类/实例 __ops__：你重载了哪些运算
assert "__add__" in MyBox.__ops__
assert "__add__" in MyBox(1).__ops__

# object 根类
assert isinstance(42, object)
assert issubclass(MyBox, object)
print("27_boxing_reflection OK")
