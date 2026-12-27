# 标准库：re（分组/码点偏移）与 collections（Counter/deque）
import re
from collections import Counter, deque

m = re.search(r"([A-Za-z]+)@([A-Za-z]+)\.com", "contact ada@xlang.com now")
assert m != None and m.group(1) == "ada" and m.group(2) == "xlang"
# 中文码点偏移与切片一致
m2 = re.search(r"你好", "前缀你好后缀")
assert m2.start() == 2 and m2.end() == 4

cnt = Counter(["a", "b", "a", "c", "a", "b"])
assert cnt["a"] == 3 and cnt.most_common(1)[0][0] == "a"

dq = deque([1, 2, 3])
dq.appendleft(0)
dq.append(4)
assert list(dq) == [0, 1, 2, 3, 4]
assert dq.popleft() == 0
print("12_re_collections OK")
