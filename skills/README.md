# x.skills — 面向 AI 的 x-lang 文档 skills

本目录是 AI 编写/审查/调试 x-lang 代码时的**结构化知识入口**。每份 `SKILL.md` 给出该主题的准确规则、已知边界与可直接读取的示例/实战路径，避免从零散文档里猜测语法。

## 使用方式

1. 先读 [`00-start/SKILL.md`](00-start/SKILL.md) 了解工具链与约定；
2. 按任务在下方索引定位对应 skill；
3. 用 `xen skills show <编号>` 直接打印正文，`xen skills search <关键词>` 全局检索；
4. 顺着 skill 中的 `example/` 与 `Practical/` 路径读取可运行代码。

| 编号 | Skill | 主题 |
|---|---|---|
| 00 | `00-start` | 工具链、运行方式、项目形态、CLI 导航 |
| 01 | `01-lexical` | 词法、字面量、运算符、可选链与空值合并 |
| 02 | `02-control` | 条件/循环/标签/match/switch/异常/with/defer |
| 03 | `03-functions` | 函数、参数、闭包、推导式、生成器、装饰器、属性元表、AST 卫生宏 |
| 04 | `04-oop` | 类、继承、参数属性、接口/concept/enum/重载、extend 扩展方法、UFCS |
| 05 | `05-types` | 类型系统、泛型、联合/可选、类型别名、装箱 |
| 06 | `06-builtins-reflection` | 内建函数、反射、内建类型方法、特殊属性与属性元表 |
| 07 | `07-stdlib` | 标准库 45 个内置模块名（含 sql/ast/peg/quote/框架层/内嵌原生库） |
| 08 | `08-concurrency` | go / chan / select / Lock / task |
| 09 | `09-packages-cli` | xen 命令、x.json/x.mod.json、ABI2、.xe、registry、ffi |
| 10 | `10-native-libs` | 内置原生库：fiso / openssl / socket（仅此三个） |
| 11 | `11-algorithms` | 算法与数据结构示例索引 |
| 12 | `12-practicals` | 实战目录导览（socket 服务器、fiso IPC、高级特性、vjs、app-state-bus 响应式状态总线、14 个独立案例） |
| 13 | `13-extensions` | 扩展能力：属性元表、卫生宏、扩展方法与 UFCS（含冲突诊断） |
| 14 | `14-reactive-syntax` | 表达式化语法：块 if/when/try、后缀 unless/until、管道 `\|>`、Swift 属性/下标/包装器、by 委托、类型类、extension 扩展/新类型与接收者函数类型、Vue 响应式原语（app 模块），含语言边界矩阵与实战配方 |
| 15 | `15-boundaries` | 语言边界与排错手册：症状 → 原因 → 解法、按主题完整边界、CLI help 速查 |

> 索引可由 `xen skills index` 重新生成到 `skills/INDEX.md`；新增/修改文档后建议跑 `xen skills check` 校验示例引用。
