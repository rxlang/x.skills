# cases/13_meta_di.x — 属性元表驱动路由 + 扩展方法 + UFCS 链式调用
#
# 组合：@route/@serialize 元表直接查表构建路由表、extend 给 dict 扩展能力、
# UFCS 把模块顶层函数当方法调用。全程无反射字符串扫描，路由与元数据一次查表。
import json

@route("/log")
class Logger:
    @serialize("text")
    def info(self, msg):
        return "[info] " + msg

@route("/repo")
class Repo:
    def __init__(self):
        self.rows = {"1": {"id": "1", "name": "ada"}, "2": {"id": "2", "name": "grace"}}

    @route("/repo/find")
    def find(self, key):
        if key not in self.rows:
            return None
        return self.rows[key]

@route("/users")
class UserService:
    def __init__(self, logger, repo):
        self.logger = logger
        self.repo = repo

    @route("/users/show")
    def show(self, key):
        row = self.repo.find(key)
        if row == None:
            return self.logger.info("用户不存在: " + key)
        return self.logger.info("用户: " + row["name"])

    @serialize("json")
    @route("/users/list")
    def list_users(self):
        return sorted(self.repo.rows.keys())

# 扩展 dict：把任意 dict 作为 JSON 文本返回（UFCS 可直接 dict.json_text()）
extend dict:
    def json_text(self):
        return json.dumps(self)

# 路由表：直接从类的 __attrs__ / __method_attrs__ 元表构建，不做运行时反射猜测
def mount(app, instances):
    for inst in instances:
        cls = inst.__class__
        for mname in cls.__method_attrs__:
            attrs = cls.__method_attrs__[mname]
            if "route" in attrs:
                app[attrs["route"]] = getattr(inst, mname)

app = {}
logger = Logger()
repo = Repo()
users = UserService(logger, repo)
mount(app, [logger, repo, users])

assert sorted(app.keys()) == ["/repo/find", "/users/list", "/users/show"]
assert app["/users/show"]("1") == "[info] 用户: ada"
assert app["/users/show"]("9") == "[info] 用户不存在: 9"
assert app["/users/list"]() == ["1", "2"]
assert app["/repo/find"]("2").json_text() == '{"id":"2","name":"grace"}'

# 类与方法的元表可被外层框架直接查询
assert UserService.__attrs__["route"] == "/users"
assert UserService.__method_attrs__["show"]["route"] == "/users/show"
assert UserService.__method_attrs__["list_users"]["serialize"] == "json"

# UFCS：顶层 helper 当方法用，链式组合
def first(rows):
    return rows[0]

def upper(s):
    return s.upper()

assert ["ada", "grace"].first().upper() == "ADA"

print("13_meta_di OK")
