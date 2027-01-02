import class app.*
a = ref(1)
calls = [0]
def calc():
    calls[0] = calls[0] + 1
    return a.value * 2
d = computed(calc)
hits = []
s = watch(d, lambda ov, nv: hits.append(1))
a.value = 2
print("没先读 .value -> 回调次数:", len(hits), "计算次数:", calls[0])
print("首次读:", d.value)
a.value = 3
print("读过后 -> 回调次数:", len(hits))
s()
