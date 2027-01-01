# 33 泛型注解：Frag[] / list[Frag] / unknown[]
#
# 数组后缀、方括号泛型、尖括号泛型三种写法等价，注解元数据统一规范化为 list<Frag>；
# satisfies / as / instanceof 在运行时按元素 / 键值 / 位置检查。

import quote
from quote import Fragment

def ok(cond, label):
    assert cond, label

# ---- 1. 三种写法等价，元数据规范化 ----
def wrap(frags: Fragment[], named: list[Fragment], loose: unknown[]) -> list[Fragment]:
    return frags

anno = wrap.__annotations__
ok(anno["frags"] == "list<Fragment>", "Fragment[] -> list<Fragment>")
ok(anno["named"] == "list<Fragment>", "list[Fragment] -> list<Fragment>")
ok(anno["loose"] == "list<unknown>", "unknown[] -> list<unknown>")
ok(anno["return"] == "list<Fragment>", "返回注解同样解析")

# 泛型别名：运行时绑定为类型描述串
type Frags = Fragment[]
type AnyList = unknown[]
type AnyValue = unknown
ok(Frags == "list<Fragment>", "type Frags = Fragment[]")
ok(AnyList == "list<unknown>", "type AnyList = unknown[]")
ok(AnyValue == "unknown", "type AnyValue = unknown")

# ---- 2. 运行时检查 ----
a = quote.fragment("const x = 1;", "js")
b = quote.fragment("let y = 2;", "js")
frags: Fragment[] = [a, b]
ok((frags satisfies Fragment[]) == frags, "Fragment[] 接受 Fragment 列表")
ok(len(frags satisfies list[Fragment]) == 2, "list[Fragment] 接受")
ok(len(frags satisfies list<Fragment>) == 2, "list<Fragment> 接受")
ok(len(frags satisfies Frags) == 2, "别名 Frags 用于 satisfies")
ok(len([] satisfies list[Fragment]) == 0, "空列表满足任意元素类型")

m = quote.fragment("x")
mixed: unknown[] = [1, "two", None, m]
ok((mixed satisfies unknown[]) == mixed, "unknown[] 接受任意列表")
ok((mixed satisfies list[unknown]) == mixed, "list[unknown] 接受")
ok((mixed satisfies list[any]) == mixed, "list[any] 接受")

d: dict[str, list[Fragment]] = {"a": [m]}
ok((d satisfies dict[str, list[Fragment]]) == d, "dict 泛型逐键值检查")
ok(({"x": 1, "y": 2} satisfies dict[str, int]) == {"x": 1, "y": 2}, "dict[str, int]")

t: tuple[int, str] = (1, "a")
ok((t satisfies tuple[int, str]) == t, "tuple 位置泛型")
ok(((1, 2) satisfies tuple[int]) == (1, 2), "tuple 单参数按同质元组")

ok(len(set([1, 2]) satisfies set[int]) == 2, "set 泛型")
ok(([[1], [2]] satisfies list[list[int]]) == [[1], [2]], "嵌套泛型")
ok((None satisfies list[int]?) is None, "可空泛型 T?")
u = [m, 1]
ok((u satisfies (Fragment | int)[]) == u, "联合元素类型 (Fragment | int)[]")

# instanceof / as
ok((frags instanceof Fragment[]) == True, "instanceof Fragment[]")
ok((["x"] as unknown[]) == ["x"], "as unknown[] 通过")

# 自定义泛型类：运行时擦除参数，按基类检查
class Box:
    pass
box = Box()
ok((box satisfies Box<int>) == box, "自定义泛型类按基类型检查")

# ---- 3. 拒绝路径：错误元素 / 键值 / 基类型 ----
def expect_fail(fn, needle):
    try:
        fn()
    except TypeError as e:
        assert needle in str(e), str(e)
        return
    raise AssertionError("应当拒绝: " + needle)

def bad1(): return ["x"] satisfies Fragment[]
def bad2(): return [1, "x"] satisfies int[]
def bad3(): return {"a": "b"} satisfies dict[str, int]
def bad4(): return (1, "a") satisfies tuple[int, int]
def bad5(): return [1] as str[int]

expect_fail(bad1, "list<Fragment>")
expect_fail(bad2, "list<int>")
expect_fail(bad3, "dict<str, int>")
expect_fail(bad4, "tuple<int, int>")
expect_fail(bad5, "str<int>")

print("GENERIC ANNOTATIONS PASSED")
