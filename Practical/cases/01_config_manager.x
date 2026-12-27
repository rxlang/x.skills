# cases/01_config_manager.x — 配置管理器：默认值合并、类型校验、concept 契约
import json

concept Validatable:
    def validate(self):
        pass

class Config:
    def __init__(self, defaults):
        self.data = dict(defaults)
    def merge(self, overrides):
        for k, v in overrides.items():
            self.data[k] = v
    def get(self, key, default=None):
        return self.data[key] if key in self.data else default
    def validate(self):
        if type(self.data["port"]) != int or self.data["port"] < 0 or self.data["port"] > 65535:
            raise ValueError("port 非法")
        if type(self.data["host"]) != str:
            raise TypeError("host 应为字符串")
        return True

cfg = Config({"host": "127.0.0.1", "port": 8080, "debug": False})
assert isinstance(cfg, Validatable) and "validate" in Validatable.__methods__
cfg.merge(json.loads('{"port": 9090, "debug": true}'))
assert cfg.validate() == True
assert cfg.get("port") == 9090 and cfg.get("debug") == True
assert cfg.get("missing", "fallback") == "fallback"

# 序列化往返
assert json.loads(json.dumps(cfg.data)) == cfg.data
try:
    cfg.merge({"port": -1})
    cfg.validate()
    assert False
except ValueError:
    pass
print("01_config_manager OK")
