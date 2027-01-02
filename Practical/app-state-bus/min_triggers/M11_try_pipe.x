# try 也是表达式；后缀修饰符可以串联
r = try:
    10 / 0
except ZeroDivisionError as e:
    67
finally:
    print("  finally 跑但不改值")
print("try 表达式值:", r)
a = True
b = False
x = 0
x += 1 if a unless b
print("串联后缀 x:", x)
x += 10 if a unless True
print("被 unless 挡住:", x)
print("管道右侧含 _:", "  air  " |> _.strip() |> _.upper())
