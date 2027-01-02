# 名义新类型 + 管道 + 后缀修饰符 + 类型类边界
extension type Meters = float

a = Meters(3)
b = a + Meters(4)
print("重新包装:", isinstance(b, Meters), b.value)
print("比较底层值不包装:", b == Meters(7), b > Meters(2))
print("管道 + _ 占位:", b |> _.value |> str)
c = Meters(9)
c = c - Meters(2) if b.value > 0 unless False
print("串联后缀:", c.value)
try:
    print(fmap(lambda x: x * 2, b))
except Exception as e:
    print("类型类边界:", type(e).__name__, str(e)[:70])
negative = Meters(-b.value)
print("一元负号不走 dunder, 手写:", negative.value)
