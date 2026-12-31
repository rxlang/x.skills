# 02 控制流、模式匹配与异常

## 何时使用
分支、循环、解构、错误恢复、资源清理。

## 核心规则
- `if / elif / else`、`for / while`（支持 `else`：仅自然结束、未 `break` 时执行）。
- 带标签的 `break <label>` / `continue <label>`：跳出或继续指定外层循环（标签写法 `outer:` 后接 for/while）。
- `match / case`：值模式、序列 `[a,b]`、映射 `{"k":v, **rest}`、类位置模式 `Point(1,2)`（由 `__match_args__` 推导）、`if` guard、通配符 `_`；顺序为 test → bind → guard。
- `switch / case`：历史形态，支持 `case 1, 2:` 与 `default:`。
- `try / except / else / finally`：`except E`（类型变量）、`except (A, B)`、裸 `raise` 重抛、自定义异常类；异常对象常用 `e.type` / `e.args` / `e.message`。
- `with expr as x:` 需要 `__enter__` / `__exit__`；`defer expr()` 在函数退出时按 **LIFO** 执行（正常返回、异常展开、生成器耗尽均触发）。
- `del x` 删除局部绑定，之后再访问抛 `UnboundLocalError`；读取未赋值的局部变量（含分支未覆盖 / 先引用后赋值）同样抛 `UnboundLocalError`（消息带变量名与行号），不会静默当作 `None`；仅作用于函数局部，不影响全局同名变量。

## 已知坑
- `defer` 后直接跟表达式，**没有冒号**（`defer cleanup()`，不是 `defer: cleanup()`）。
- `Lock()` 没有 `__enter__`，`with lk:` 无效，用 `acquire()` / `release()`。
- `str(obj)` 不一定调用自定义 `__str__`；可直接调用 `obj.__str__()`。

## 示例
- [`example/language/03_control_flow.x`](../example/language/03_control_flow.x)
- [`example/language/04_match_switch.x`](../example/language/04_match_switch.x)
- [`example/language/05_exceptions.x`](../example/language/05_exceptions.x)
- [`example/language/06_with_defer.x`](../example/language/06_with_defer.x)
- [`example/language/24_defer_lifo.x`](../example/language/24_defer_lifo.x)（defer LIFO：正常/异常/生成器）
- [`example/language/26_del_unbound.x`](../example/language/26_del_unbound.x)（del + UnboundLocalError）

## 实战
- [`Practical/vjs/src/vjs_template.x`](../Practical/vjs/src/vjs_template.x)（栈式解析 + match/case 分派 + defer 作用域清理）
