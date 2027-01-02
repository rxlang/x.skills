# 01 一次性订阅：watch 回调里自己 stop() 摘掉自己
# 白捡 once / 自注销插件语义，不需要任何框架
import class app.*

n = ref(0)
hits = []

def once(nv, ov):
    hits.append(nv)
    print("  once:", ov, "->", nv)
    stop()

stop = watch(n, once)
eff = watch_effect(lambda: print("  effect: n =", n.value))

n.value = 1
n.value = 2
eff()
n.value = 3
print("hits:", hits, " (只有第一次)")
