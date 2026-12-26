# 14 容器：list / tuple / dict / set / bytearray 与切片、UTF-8 码点语义
a = [3, 1, 2]
a.append(4); a.sort()
assert a == [1, 2, 3, 4] and a.pop() == 4
assert a[::-1] == [3, 2, 1] and a[1:3] == [2, 3]

t = (1, 2, 3)
assert len(t) == 3 and t[1] == 2

d = {"a": 1, "b": 2}
d.update({"c": 3})
assert d.get("x", 0) == 0 and d.pop("c") == 3
merged = {**d, "b": 20, "z": 9}
assert merged == {"a": 1, "b": 20, "z": 9}

s = {1, 2, 3} | {3, 4}
assert s == {1, 2, 3, 4} and (s & {2, 4}) == {2, 4}

b = bytearray("abc")
b.append(100)
assert b.decode() == "abcd" and len(b) == 4

# UTF-8 字符串按码点计长/切片/迭代
u = "你好世界"
assert len(u) == 4 and u[1:3] == "好世"
assert list(u) == ["你", "好", "世", "界"]
print("14_collections OK")
