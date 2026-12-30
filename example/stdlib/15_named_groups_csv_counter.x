# re 命名组 + csv.read 列表 + Counter 下标自增 + chan for 迭代
import re
import csv
from collections import Counter

# 命名组 (?P<name>...) 与反向引用 (?P=name)
m = re.search(r"(?P<user>\w+)@(?P<host>\w+\.\w+)", "ada@rxlang.dev")
assert m.group("user") == "ada"
assert m.group("host") == "rxlang.dev"
assert m.groupdict() == {"user": "ada", "host": "rxlang.dev"}
assert m.span("user") == (0, 3)
assert re.search(r"(?P<w>\w+) (?P=w)", "go go") != None

# csv.read 接受行列表 / 文本行列表 / CSV 文本
rows = [["name", "score"], ["ada", "90"]]
assert csv.read(rows) == rows
assert csv.read(["name,score", "ada,90"]) == rows
assert csv.read(csv.write(rows)) == rows

# Counter 空构造 + 下标自增
c = Counter()
for w in ["x", "y", "x", "x"]:
    c[w] += 1
assert c["x"] == 3 and c["y"] == 1 and c.total() == 4
assert c.most_common(1) == [["x", 3]]

# chan 的 for 迭代
ch = make(chan int, 4)
for k in range(1, 4):
    ch <- k
ch.close()
got = []
for x in ch:
    got.append(x)
assert got == [1, 2, 3]
print("14_named_groups_csv_counter OK")
