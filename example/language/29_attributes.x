# 29 属性元表（attributes）：@route / @inject / @serialize / @meta / @attr
# 走轻量元数据，编译期写入对象元表，反射 / cordis / ServiceLoader / proxy 直接查。

# ---- 函数属性：无参属性值为 True，带参属性在定义处求值 ----
@route("/users")
@inject
@serialize("json")
@attr("tag", "v1")
def get_users():
    return [1, 2, 3]

assert get_users.__attrs__ == {
    "route": "/users",
    "inject": True,
    "serialize": "json",
    "tag": "v1",
}
assert "__attrs__" in dir(get_users)
assert getattr(get_users, "__attrs__")["route"] == "/users"

# 属性参数可以是表达式
PREFIX = "/api"
@route(PREFIX + "/health")
def health():
    return "ok"
assert health.__attrs__["route"] == "/api/health"

# 通用形式：@attr(name=value)
@attr(priority=9)
def worker():
    return 42
assert worker.__attrs__["priority"] == 9

# ---- 普通运行时装饰器语义不变，可与属性混用 ----
def wrap(fn):
    def inner():
        return fn() + 1
    return inner

@wrap
@route("/wrapped")
def base():
    return 10
assert base() == 11
assert base.__attrs__["route"] == "/wrapped"

# ---- 类属性、字段属性与方法属性 ----
@inject
@route("/svc")
@serialize
class Service:
    @serialize("json")
    @attr("required", True)
    name: str = "demo"

    @inject
    @route("/svc/run")
    def run(self):
        return self.name

assert Service.__attrs__["route"] == "/svc"
assert Service.__attrs__["inject"] is True
assert Service.__attrs__["serialize"] is True

# 字段属性：字段名 -> 属性字典（有/无类型注解都可）
assert Service.__field_attrs__["name"]["serialize"] == "json"
assert Service.__field_attrs__["name"]["required"] is True

class Model:
    @serialize("csv")
    title = "t"
assert Model.__field_attrs__["title"]["serialize"] == "csv"

# 方法元数据：方法名 -> 属性字典
assert Service.__method_attrs__["run"]["inject"] is True
assert Service.__method_attrs__["run"]["route"] == "/svc/run"

# 实例与绑定方法自动转发到类 / 函数的元表
s = Service()
assert s.__attrs__["route"] == "/svc"
assert s.__field_attrs__["name"]["serialize"] == "json"
assert s.__method_attrs__["run"]["route"] == "/svc/run"
assert s.run.__attrs__["route"] == "/svc/run"
assert s.run() == "demo"

# ---- 框架层直接消费元表 ----
import cordis
import proxy
import util

ctx = cordis.Context()
ctx.set("svc", Service())
assert ctx.get("svc").__attrs__["route"] == "/svc"

loader = util.ServiceLoader(Service)
loader.register("svc_impl", Service(), priority=1)
items = loader.providers()
assert len(items) == 1
assert items[0].__attrs__["route"] == "/svc"

p = proxy.create(Service(), lambda pr, m, args, proceed: proceed())
assert p.__attrs__["route"] == "/svc"

print("29_attributes OK")
