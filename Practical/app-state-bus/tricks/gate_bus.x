# 07 __all__ 是能力门控，computed 是惰性初始化：导入面 + 按需计算
import class app.*

__all__ = ["api", "value"]

init_hits = [0]
value = ref(1)
_secret = ref("不要从 * 看见我")

def boot():
    init_hits[0] = init_hits[0] + 1
    print("  [lazy] 第", init_hits[0], "次计算")
    return 67

lazy = computed(boot)

def api():
    return "public"
