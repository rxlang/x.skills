import class app.*
n = ref(0)
stop = [None]
def once(nv, ov):
    print("  once:", ov, "->", nv, "（就在这一次写里）")
    stop[0]()
stop[0] = watch(n, once)
print("写 1 前")
n.value = 1
print("写 2 前")
n.value = 2
print("写 3 前")
n.value = 3
