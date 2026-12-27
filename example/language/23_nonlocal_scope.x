# 23 作用域：nonlocal 跨 class 作用域、闭包 cell 透传
def outer():
    v = 10
    class Inner:
        def bump(self):
            nonlocal v
            v = v + 1
            return v
    return Inner()

i = outer()
assert i.bump() == 11
assert i.bump() == 12

# 不写 nonlocal 也能读外层变量
def outer2():
    v = 42
    class Inner:
        def show(self):
            return v
    return Inner()
assert outer2().show() == 42

# 多层函数 + class
def outer3():
    v = 100
    def mid():
        class Inner:
            def bump(self):
                nonlocal v
                v += 5
                return v
        return Inner()
    return mid()
j = outer3()
assert j.bump() == 105
assert j.bump() == 110

# 多层 class 嵌套
def outer4():
    v = 1
    class A:
        class B:
            def bump(self):
                nonlocal v
                v *= 3
                return v
    return A.B()
k = outer4()
assert k.bump() == 3
assert k.bump() == 9

# 类属性与外层同名不冲突
def outer5():
    v = 7
    class Inner:
        v = 99
        def getv(self):
            nonlocal v
            return v
    return Inner()
assert outer5().getv() == 7
print("23_nonlocal_scope OK")
