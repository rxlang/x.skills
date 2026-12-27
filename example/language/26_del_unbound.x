# 26 del 局部变量与 UnboundLocalError
def f():
    x = 10
    del x
    return x          # 删除后再访问 -> UnboundLocalError

err = None
try:
    f()
except UnboundLocalError as e:
    err = e
assert err != None

# del 只作用于局部，不影响全局同名
g = 99
def h():
    g = 1
    del g
    return "local deleted"
assert h() == "local deleted" and g == 99
print("26_del_unbound OK")
