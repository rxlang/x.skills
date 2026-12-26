# vjs_concepts.x — 运行时结构化约束的模块导出面
# 收口层后 concept 名会注册进模块命名空间，dir(mod) / getattr(mod, ...) 可取到，
# 入口不再需要自己定义一遍。
concept DirectiveHandler:
    def describe(self) -> str:
        pass

concept MacroHandler:
    def describe(self) -> str:
        pass

type Flag = int

HANDLER_CONCEPTS = ["DirectiveHandler", "MacroHandler"]
