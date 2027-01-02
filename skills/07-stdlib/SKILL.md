# 07 标准库（45 个内置模块名，满血版）

## 何时使用
文件/系统、数据编码、正则、数据库、元编程、解析与插件框架。

## 模块清单

> 口径与 `x-lang/src/compiler.cpp` 一致：编译器 `isBuiltinModuleName` 共注册 **45 个内置模块名**（43 个顶层模块名 + `os.path`、`urllib.parse` 2 个子模块名）。`cmd`（全局指令管理）见 [09 packages-cli](09-packages-cli/SKILL.md)；内嵌原生库 `fiso` / `socket` / `openssl` 详见 [10 native-libs](10-native-libs/SKILL.md)。

| 组 | 模块 |
|---|---|
| 系统/IO | `sys` `os`（含 `os.path` 与 `os.walk`） `os.path` `system` `pathlib` `shutil` `time` `datetime` `argparse` |
| 数值/随机 | `math` `random` `statistics` `heapq` `bisect` |
| 数据/编码 | `json` `csv` `struct` `string` `textwrap` `base64` `binascii` `hashlib` `uuid` `urllib` `urllib.parse` |
| 文本 | `re`（`DOTALL`/`IGNORECASE`/`MULTILINE`，偏移为码点；支持位置分组 `m.group(1)` 与 `(?P<name>...)` 命名组 / `(?P=name)` 反向引用，配 `m.group("name")` `m.groupdict()` `m.start("name")` 等） |
| 函数/容器 | `collections`（`Counter`/`deque`） `itertools`（返回列表） `functools`（`reduce`/`partial`） |
| 数据库 | `sql`（内嵌 SQLite 3.49：`open`/`exec`/`query`/`prepare`） `registry`（类 Windows 注册表） |
| 元编程 | `ast`（`parse`/`dump`/`walk`/`NodeVisitor`/`register_grammar`） `tokenize` |
| 解析/生成 | `peg`（解析组合子 + 可组合语法：`cut`/`commit`+`label`+`recover`/`parse_report` 错误边界、`grammar`/`compose`/`extend`/`override`/`scoped`+`rule`/`named` 语法一等值、`scope`/`declare`/`resolve`/`symbol` 符号绑定、`indent`/`dedent`/`line` 缩进词法层、左递归+packrat、`state`/`state.update` 增量重解析） `quote`（准引用/codegen） `sourcemap`（Source Map v3） |
| 框架层 | `cordis` `util`（含 `util.ServiceLoader`） `proxy` `buildgraph` / `incremental` `cmd`（全局指令管理） |
| 响应式 | `app`（**语言内核** Vue 风格响应式原语：`ref`/`reactive`/`computed`/`watch`/`watch_effect`/`define_model`/`create_app`/`h`，组件模板渲染；`import class app.*` 通配导入；详见 [14 reactive-syntax](14-reactive-syntax/SKILL.md)） |
| 内嵌原生库 | `fiso` `socket` `openssl`（与 `xen` 一体编译，无需 `xen add`，仅位置参数；详见 [10 native-libs](10-native-libs/SKILL.md)） |

合计 45 个内置模块名（43 个顶层 + `os.path`、`urllib.parse` 子模块名）；`app` 为语言内核响应式模块（随 `import` 按需实例化，不在常规标准库清单计数内）。

## 关键约定与语言细节
- `os.path` 既是扁平别名（`os.path_join`）也是子命名空间（`os.path.join`），`import os.path` 同样可用。
- `system.popen(cmd[, mode="r"[, data=None]])`：`mode="r"` 读取 stdout 返回 `str`，`mode="w"` 写入 stdin 返回退出码 `int`；`os.popen` 为别名。仅位置参数，错误用法给出准确签名（`xen help system.popen`）。
- `system.system(cmd) -> int`（`os.system(cmd)` 为别名）：经 `/bin/sh -c` 执行命令返回退出码，`0` 成功、`128+信号` 被信号终止、`-1` 无法启动；`xen help system.system`。
- `csv.write(rows)` 把行列表序列化为**字符串**；`csv.read` 同时接受 CSV 文本、行列表（如 `csv.write` 的 rows）与文本行列表，统一返回行列表——`csv.read(csv.write(rows)) == rows`。
- `binascii.hexlify/unhexlify/crc32` 处理字节；`base64` / `hashlib` / `uuid` 中 `uuid4()` 直接返回 36 字符字符串，`uuid` 模块提供 `uuid1`/`uuid4`/`uuid5`（无 `uuid3`）。
- `datetime.date(...).isoformat()` 含时间部分（如 `"2026-12-27T00:00:00"`）；`statistics.median` 返回浮点。
- `collections.Counter` 可空构造 `Counter()` 后 `c[k] += 1` 逐个累加（已实现 `__getitem__`/`__setitem__`），也可由可迭代对象初始化；`c[k]` 不存在时返回 `0`。
- `re` 匹配对象用 `m.group(n)` / `m.group("name")` 取位置/命名分组，`m.groupdict()` 取命名组字典，`m.start()`/`m.end()`/`m.span()` 返回码点偏移（同样接受组名）；`re.compile` 返回可复用 pattern。
- `re.sub(pattern, repl, text)`：`repl` 可为 `str` 或**回调**（收匹配对象、须返回 `str`）；非 str 且不可调用（或回调返回非 str）抛 `TypeError`，不会静默字符串化。
- 文本模式读文件（默认 / `"r"`）严格按 UTF-8 解码，非 UTF-8 字节抛 `UnicodeDecodeError`（消息含路径/字节偏移/首字节并提示用 `"rb"`）；二进制模式 `open(p, "rb").read()` 返回 `bytearray`，`write` 接受 `bytearray`/`bytes` 按原始字节写。
- `argparse.ArgumentParser([prog])` + `add_argument`（`--name`、位置参数、`type=int`/`float`、`default`、`action="store_true"`、`required`、`choices`、`dest`、`help`）链式返回 parser；`parse_args([argv])` 返回参数命名空间（属性访问，如 `args.port`），缺省取 `sys.argv[1:]`。注意短选项别名与长选项同写时按长选项 `dest` 解析。
- `json.loads` 输出字典的键顺序不承诺（当前按键名排序），不要依赖源文本键序；需要稳定顺序显式 `sorted(d.keys())`。
- `ast` 为自定义 grammar 提供统一诊断出口：`ast.line_col(src, offset)`（0-based 码点 → `{line,col,offset}`）、`ast.diagnostic(src, offset, expected, filename, span)`、`ast.fail(...)`（抛出与 `peg.parse` / 内置语法同格式的 `SyntaxError: file:line:col: 期望 X（行 l 列 c，偏移 a..b）`）。
- `itertools` 函数返回列表（非惰性）；`heapq` 不能直接比较 tuple 元素。
- `sourcemap.SourceMap` 行列 API 为 **1-based**，`add_mapping` / `add_node` / `emit` / `to_json` / `save`。
- `quote.template` 占位符 `@{name[:filter]}`，过滤器 `:lit` `:raw` `:ident` `:json`。
- `peg` 可组合语法：`peg.grammar(name, rules, start=...)` 返回语法一等值（`parse` / `rule(name)` / `names()` / `name` / `entry`），`compose` `extend` `override` `scoped` 做继承/覆盖/按域挂载；`peg.rule(name)`/`named(name)` 为命名引用。`peg.parse_report(rule, text, filename)` 不抛异常，返回 `{ok, value, errors}`，每条诊断与期望项带 `line/col/end_line/end_col`（1-based 码点）与 `offset/end_offset`（码点）、`byte_start/byte_end`（UTF-8 字节），与 `ast.line_col`、`sourcemap`、节点位置同口径。`peg.state(rule, text)` 的快照可 `update(text)` 增量重解析（结果与全量一致，带符号原语的语法自动走全量）。

## 示例（全部可运行）
- [`example/stdlib/01_sys_os_path.x`](../example/stdlib/01_sys_os_path.x)
- [`example/stdlib/16_system_popen.x`](../example/stdlib/16_system_popen.x)（shell 命令执行与参数错误提示）
- [`example/stdlib/02_math_random_statistics.x`](../example/stdlib/02_math_random_statistics.x)
- [`example/stdlib/03_json_csv_struct.x`](../example/stdlib/03_json_csv_struct.x)
- [`example/stdlib/04_hash_encoding.x`](../example/stdlib/04_hash_encoding.x)
- [`example/stdlib/05_time_datetime.x`](../example/stdlib/05_time_datetime.x)
- [`example/stdlib/06_functional_containers.x`](../example/stdlib/06_functional_containers.x)
- [`example/stdlib/07_sql.x`](../example/stdlib/07_sql.x)
- [`example/stdlib/08_ast_tokenize_meta.x`](../example/stdlib/08_ast_tokenize_meta.x)
- [`example/stdlib/09_peg_quote.x`](../example/stdlib/09_peg_quote.x)
- [`example/stdlib/19_peg_composable.x`](../example/stdlib/19_peg_composable.x)（可组合语法：错误边界 / grammar 继承 / 符号 / 缩进 / 左递归 / 增量重解析）
- [`example/stdlib/10_framework_layer.x`](../example/stdlib/10_framework_layer.x)
- [`example/stdlib/11_sql_transactions.x`](../example/stdlib/11_sql_transactions.x)
- [`example/stdlib/12_re_collections.x`](../example/stdlib/12_re_collections.x)
- [`example/stdlib/13_datetime_uuid.x`](../example/stdlib/13_datetime_uuid.x)
- [`example/stdlib/15_named_groups_csv_counter.x`](../example/stdlib/15_named_groups_csv_counter.x)（命名组 / csv 列表 / Counter 自增 / chan 迭代）
- [`example/stdlib/17_argparse_cli.x`](../example/stdlib/17_argparse_cli.x)（命令行参数解析）
- [`example/stdlib/18_ast_diagnostics.x`](../example/stdlib/18_ast_diagnostics.x)（ast 统一诊断出口与自定义 grammar）
