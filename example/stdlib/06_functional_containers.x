# 标准库：collections / itertools / functools / heapq / bisect
import collections
import itertools
import functools
import heapq
import bisect

dq = collections.deque([1, 2, 3])
dq.appendleft(0)
assert list(dq) == [0, 1, 2, 3]
assert list(dq.popleft()) if False else dq.popleft() == 0

assert list(itertools.chain([1, 2], [3])) == [1, 2, 3]
assert itertools.repeat(7, 3) == [7, 7, 7]
assert itertools.accumulate([1, 2, 3, 4]) == [1, 3, 6, 10]
assert functools.reduce(lambda a, b: a + b, [1, 2, 3, 4], 0) == 10
f = functools.partial(lambda a, b: a * b, 6)
assert f(7) == 42

h = []
for x in [3, 1, 2]: heapq.heappush(h, x)
assert heapq.heappop(h) == 1
a = [1, 3, 5, 7]
assert bisect.bisect_left(a, 5) == 2 and bisect.bisect_right(a, 5) == 3
print("06_functional_containers OK")
