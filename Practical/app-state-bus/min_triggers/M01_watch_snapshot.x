import class app.*
a = ref(1)
b = computed(lambda: a.value * 2)
c = computed(lambda: b.value + 10)
d = computed(lambda: b.value + c.value)
def on_d(nv, ov):
    print("  回调参数 nv/ov:", nv, "/", ov, "｜此刻 d.value =", d.value)
print("初值 d:", d.value)
s = watch(d, on_d)
print("写 a=2")
a.value = 2
print("写 a=3")
a.value = 3
s()
