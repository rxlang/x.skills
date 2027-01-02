import class app.*
d = reactive({"items": ["a"]})
hits = []
c = computed(lambda: len(d.items))
print("初读 c:", c.value)
s = watch(c, lambda nv, ov: hits.append((nv, ov)))
d.items.append("c")
print("原地 append 后:", d.items, "｜c.value 仍是:", c.value, "｜通知数:", len(hits))
d.items = d.items + ["b"]
print("整体写回，通知:", hits, "｜此刻 c.value:", c.value)
s()
r = ref(["a"])
h2 = []
c2 = computed(lambda: len(r.value))
print("ref 初读:", c2.value)
s2 = watch(c2, lambda nv, ov: h2.append(1))
r.value.append("b")
print("ref 原地 append:", r.value, "｜c2.value 仍是:", c2.value, "｜通知数:", len(h2))
s2()
