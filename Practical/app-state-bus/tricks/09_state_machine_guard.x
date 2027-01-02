# 09 watch 当守卫：非法转移在回调里回滚，guard 防递归；后缀修饰符联动
import class app.*

state = ref("空闲")
allowed = {"空闲": ["运行"], "运行": ["空闲", "完成"], "完成": ["空闲"]}
guard = [False]
violations = []

last = ["空闲"]

def on_state(nv, ov):
    if guard[0]:
        return None
    # 回调里写同源时 ov/nv 会错位，以 state.value + 自维护上一态为准
    cur = state.value
    ok = last[0] in allowed and cur in allowed[last[0]]
    print("  " + ("允许 " if ok else "拒绝 ") + last[0] + " -> " + cur)
    if not ok:
        violations.append((last[0], cur))
        guard[0] = True
        state.value = last[0]     # 同一次写栈里再次触发 watch，被 guard 挡住
        guard[0] = False
    else:
        last[0] = cur

s = watch(state, on_state)
state.value = "完成"              # 非法
state.value = "运行"              # 合法
state.value = "完成"              # 合法
state.value = "运行"              # 非法

i = 0
i += 1 until i >= 3              # Ruby 后缀 until
print("until 结果:", i)
print("全通过") unless len(violations) > 5
print("违规次数:", len(violations), " 最终状态:", state.value)
s()
