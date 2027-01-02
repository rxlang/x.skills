import class app.*
state = ref("空闲")
allowed = {"空闲": ["运行"], "运行": ["完成"], "完成": ["空闲"]}
last = ["空闲"]
guard = [False]
viol = []
def on_state(ov, nv):
    if guard[0]: return None
    cur = state.value
    ok = cur in allowed[last[0]]
    print("  " + ("允许 " if ok else "拒绝 ") + last[0] + " -> " + cur)
    if not ok:
        viol.append(1)
        guard[0] = True
        state.value = last[0]
        guard[0] = False
    else:
        last[0] = cur
s = watch(state, on_state)
state.value = "完成"
state.value = "运行"
state.value = "完成"
state.value = "运行"
print("违规次数:", len(viol), "最终状态:", state.value)
s()
