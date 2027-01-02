# 02 computed DAG 作增量引擎：状态总线放在模块里，订阅在别的文件注册
import class app.*

a = ref(1)
calls = [0]
log = []
guard = [False]

def calc():
    calls[0] = calls[0] + 1
    return a.value * 2

b = computed(calc)
c = computed(lambda: b.value + 10)
d = computed(lambda: b.value + c.value)

def undo():
    if len(log) == 0:
        return None
    old = log[-1]
    log.pop()
    guard[0] = True
    a.value = old
    guard[0] = False
    return old
