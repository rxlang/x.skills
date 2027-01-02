# example — 可运行示例集

所有示例都是自包含的 `.x` 程序，用 `xen run <路径>` 直接运行，含确定性断言并以 `OK` 收尾。

| 子目录 | 覆盖 | 数量 |
|---|---|---|
| [`language/`](language/) | 词法/字面量、运算符、控制流、match/switch、异常、with/defer、函数、闭包与推导式、生成器、装饰器、类、OOP 进阶、类型系统、容器、字符串与正则、反射、文件 I/O、元编程、并发、模块、ffi，以及类型别名编译期展开、nonlocal 跨类、defer LIFO、仅关键字参数与 lambda、del/UnboundLocalError、装箱反射、++/-- 自增自减、属性元表、AST 卫生宏、extend/UFCS、上下文关键字与冲突诊断、Frag[]/list[Frag]/unknown[] 泛型注解、表达式化语法（34）、Vue 响应式原语（35）、组合与边界实战（36）、响应式 Todo（37）、多渲染目标（38） | 38 |
| [`algorithms/`](algorithms/) | 排序、搜索、图、动态规划、字符串算法、数论、数据结构、回溯、位运算与几何、函数式、线段树、并查集/Kruskal、拓扑排序 | 13 |
| [`stdlib/`](stdlib/) | sys/os/path、system.popen、math/random/statistics、json/csv/struct、hash/编码、time/datetime、函数式容器、sql、ast/tokenize/meta、peg/quote、框架层、sql 事务、re/collections、datetime/uuid、自定义下载器 d.x、命名组/csv 列表/Counter/chan 迭代、argparse 命令行解析、ast 统一诊断出口与自定义 grammar、peg 可组合语法 | 19 |
| [`native/`](native/) | 内置原生库 fiso（pipe/fifo/shm+sem）、socket（pair/tcp/http）、openssl（hash/hmac/hkdf/pbkdf2/aes-gcm/x509） | 8 |

合计 **78 个**可运行示例（含 5 个表达式化语法 / Vue 原生响应式示例：34–38）。

`fiso` / `socket` / `openssl` 已随 `xen` 一体编译，直接 `import`，无需预先安装包。

bionic（Android/Termux）平台下 `fiso` 不支持 System V 信号量 / SysV IPC 与 POSIX mqueue、`shm_open`（调用抛 `OSError`），示例已做捕获跳过。
