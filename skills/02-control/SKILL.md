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
- **块表达式**：`if` / `when` / `try` 可作为赋值右侧，值为分支最后一个表达式语句；仅语句级（括号内缩进块被抑制），`when` 分支必须 `case` 前缀且精确匹配。
- **后缀修饰符**：`stmt if/unless/while/until cond`（`unless = if not`、`until = while not`），可串联；`unless` / `until` 也有普通语句形式。详见 [14-reactive-syntax](../14-reactive-syntax/SKILL.md) §块表达式/后缀修饰符。

## 已知坑
- `defer` 后直接跟表达式，**没有冒号**（`defer cleanup()`，不是 `defer: cleanup()`）。
- `Lock()` 没有 `__enter__`，`with lk:` 无效，用 `acquire()` / `release()`。
- `str(obj)` 不一定调用自定义 `__str__`；可直接调用 `obj.__str__()`。
- `when` 表达式分支漏写 `case` 会编译报错；块表达式不能写在括号子表达式里。详见 [15-boundaries](../15-boundaries/SKILL.md)。

## 示例
- [`example/language/03_control_flow.x`](../example/language/03_control_flow.x)
- [`example/language/04_match_switch.x`](../example/language/04_match_switch.x)
- [`example/language/05_exceptions.x`](../example/language/05_exceptions.x)
- [`example/language/06_with_defer.x`](../example/language/06_with_defer.x)
- [`example/language/24_defer_lifo.x`](../example/language/24_defer_lifo.x)（defer LIFO：正常/异常/生成器）
- [`example/language/26_del_unbound.x`](../example/language/26_del_unbound.x)（del + UnboundLocalError）
- [`example/language/34_expressive_forms.x`](../example/language/34_expressive_forms.x)（块 if/when/try 表达式、后缀 unless/until）

## 实战
- [`Practical/vjs/src/vjs_template.x`](../Practical/vjs/src/vjs_template.x)（栈式解析 + match/case 分派 + defer 作用域清理）
