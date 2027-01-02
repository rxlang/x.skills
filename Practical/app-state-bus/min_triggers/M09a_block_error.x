# 块表达式 + 后缀修饰符 + 管道 + when 的一行流
ready = True
skip = False
x = if ready: 10 elif not ready: 20 else: -1
print("块表达式:", x)
y = x |> (_ + 5) unless skip
print("管道 + 后缀 unless:", y)
i = 0
i += 1 until i >= 3
print("后缀 until:", i)
v = when 90:
    case 95: "错"
    case 90: "精确命中"
    case _: "兜底"
print("when 块表达式:", v)
d = {"a": 1}
print("空值合并 + 可选链:", d?.get("a") ?? 0, d?.get("b") ?? 67)
