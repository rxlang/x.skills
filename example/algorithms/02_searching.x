# 算法：二分查找（左右边界）、旋转数组搜索、哈希两数之和
def lower_bound(a, target):
    lo, hi = 0, len(a)
    while lo < hi:
        mid = (lo + hi) // 2
        if a[mid] < target: lo = mid + 1
        else: hi = mid
    return lo

def upper_bound(a, target):
    lo, hi = 0, len(a)
    while lo < hi:
        mid = (lo + hi) // 2
        if a[mid] <= target: lo = mid + 1
        else: hi = mid
    return lo

a = [1, 2, 2, 2, 4, 7]
assert lower_bound(a, 2) == 1 and upper_bound(a, 2) == 4
assert lower_bound(a, 5) == 5 and lower_bound(a, 9) == 6

def search_rotated(a, target):
    lo, hi = 0, len(a) - 1
    while lo <= hi:
        mid = (lo + hi) // 2
        if a[mid] == target: return mid
        if a[lo] <= a[mid]:
            if a[lo] <= target and target < a[mid]: hi = mid - 1
            else: lo = mid + 1
        else:
            if a[mid] < target and target <= a[hi]: lo = mid + 1
            else: hi = mid - 1
    return -1
assert search_rotated([4, 5, 6, 7, 0, 1, 2], 0) == 4
assert search_rotated([4, 5, 6, 7, 0, 1, 2], 3) == -1

def two_sum(a, target):
    seen = {}
    for i, v in enumerate(a):
        if target - v in seen: return [seen[target - v], i]
        seen[v] = i
    return None
assert two_sum([2, 7, 11, 15], 9) == [0, 1]
print("02_searching OK")
