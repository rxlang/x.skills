# 16 反射与自描述：dir/getattr/setattr/hasattr/isinstance/issubclass/type/id/callable
concept Runner:
    def run(self):
        pass

class Plugin:
    """插件基类"""
    kind = "base"
    def run(self): return "base"

class HttpPlugin(Plugin):
    kind = "http"
    def run(self): return "http"

p = HttpPlugin()
assert hasattr(p, "run") and callable(getattr(p, "run"))
assert getattr(p, "run")() == "http"
setattr(p, "tag", "v1")
assert p.tag == "v1" and "tag" in dir(p)
assert isinstance(p, Plugin) and issubclass(HttpPlugin, Plugin)
assert p.__class__ == HttpPlugin and type(p) == HttpPlugin
assert isinstance(id(p), int)
assert "run" in Runner.__methods__ and "__methods__" in dir(Runner) and isinstance(p, Runner)
print("16_reflection OK")
