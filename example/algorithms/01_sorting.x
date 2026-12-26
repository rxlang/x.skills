# 算法：快速排序、归并排序、堆排序与计数排序
import random

def quicksort(a):
    if len(a) <= 1: return list(a)
    pivot = a[len(a) // 2]
    left = [x for x in a if x < pivot]
    mid = [x for x in a if x == pivot]
    right = [x for x in a if x > pivot]
    return quicksort(left) + mid + quicksort(right)

def mergesort(a):
    if len(a) <= 1: return list(a)
    m = len(a) // 2
    l, r = mergesort(a[:m]), mergesort(a[m:])
    out, i, j = [], 0, 0
    while i < len(l) and j < len(r):
        if l[i] <= r[j]: out.append(l[i]); i += 1
        else: out.append(r[j]); j += 1
    return out + l[i:] + r[j:]

def count_sort(a, hi):
    cnt = [0] * (hi + 1)
    for x in a: cnt[x] += 1
    out = []
    for v in range(hi + 1):
        for _ in range(cnt[v]): out.append(v)
    return out

data = [5, 3, 8, 1, 9, 2, 7, 3]
expected = sorted(data)
assert quicksort(data) == expected
assert mergesort(data) == expected
assert count_sort(data, 9) == expected

rng = random.Random(42)
big = [rng.randint(0, 100) for _ in range(120)]
assert quicksort(big) == sorted(big) and mergesort(big) == sorted(big)
print("01_sorting OK")
