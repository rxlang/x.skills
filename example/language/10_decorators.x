# 10 装饰器：函数包装、参数透传与元数据
def trace(fn):
    def wrapper(*args):
        print("call " + fn.__name__)
        return fn(*args)
    return wrapper

@trace
def add(a, b):
    """两数相加"""
    return a + b

assert add(3, 4) == 7
assert add(3, 4) == 7

def repeat(times):
    def deco(fn):
        def wrapper(*args):
            r = None
            for _ in range(times):
                r = fn(*args)
            return r
        return wrapper
    return deco

state = [0]
@repeat(3)
def bump(x):
    state[0] += 1
    return state[0]
assert bump(0) == 3
print("10_decorators OK")
