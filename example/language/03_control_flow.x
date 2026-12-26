# 03 控制流：if/elif/else、for/while + else、标签 break/continue、assert、del
def classify(n):
    if n < 0: return "neg"
    elif n == 0: return "zero"
    else: return "pos"
assert [classify(-1), classify(0), classify(5)] == ["neg", "zero", "pos"]

# for/while 的 else 只在自然结束（未被 break）时执行
out = []
for i in range(4):
    if i == 2: break
    out.append(i)
else:
    out.append(999)
assert out == [0, 1]

out2 = []
for i in range(3):
    out2.append(i)
else:
    out2.append("done")
assert out2 == [0, 1, 2, "done"]

# 带标签的 break / continue（跳出/继续指定外层循环）
found = None
outer:
for i in range(1, 5):
    for j in range(1, 5):
        if i * j == 6:
            found = (i, j)
            break outer
assert found == (2, 3)

kept = []
outer2:
for i in range(3):
    for j in range(3):
        if j == 1:
            continue outer2
        kept.append((i, j))
assert len(kept) == 3

# del 删除局部绑定，之后再访问抛 UnboundLocalError
def try_del():
    tmp = 123
    del tmp
    print(tmp)
try:
    try_del()
    assert False
except UnboundLocalError:
    pass
print("03_control_flow OK")
