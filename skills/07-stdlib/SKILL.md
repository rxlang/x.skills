# 07 标准库（41 个内置模块名，满血版）

## 何时使用
文件/系统、数据编码、正则、数据库、元编程、解析与插件框架。

## 模块清单

> 口径与 `x-lang/README.md` 一致：编译器 `isBuiltinModuleName` 共注册 **41 个内置模块名**（含 `os.path`、`urllib.parse` 两个子命名空间别名；按功能去重约 35 个顶层模块）。另有 `cmd`（全局指令管理）见 [09 packages-cli](09-packages-cli/SKILL.md)。

| 组 | 模块 |
|---|---|
| 系统/IO | `sys` `os`（含 `os.path` 与 `os.walk`） `os.path` `pathlib` `shutil` `time` `datetime` `argparse` |
| 数值/随机 | `math` `random` `statistics` `heapq` `bisect` |
| 数据/编码 | `json` `csv` `struct` `string` `textwrap` `base64` `binascii` `hashlib` `uuid` `urllib` `urllib.parse` |
| 文本 | `re`（`DOTALL`/`IGNORECASE`/`MULTILINE`，偏移为码点；支持位置分组 `m.group(1)`，无 `(?P<name>...)` 命名组） |
| 函数/容器 | `collections`（`Counter`/`deque`） `itertools`（返回列表） `functools`（`reduce`/`partial`） |
| 数据库 | `sql`（内嵌 SQLite 3.49：`open`/`exec`/`query`/`prepare`） `registry`（类 Windows 注册表） |
| 元编程 | `ast`（`parse`/`dump`/`walk`/`NodeVisitor`/`register_grammar`） `tokenize` |
| 解析/生成 | `peg`（解析组合子） `quote`（准引用/codegen） `sourcemap`（Source Map v3） |
| 框架层 | `cordis` `util.ServiceLoader` `proxy` `buildgraph` / `incremental` `cmd`（全局指令管理） |

合计 41 个内置模块名（含 `os.path`、`urllib.parse` 子命名空间别名）。

## 关键约定与语言细节
- `os.path` 既是扁平别名（`os.path_join`）也是子命名空间（`os.path.join`），`import os.path` 同样可用。
- `csv.write(rows)` 把行列表序列化为**字符串**，`csv.read(text)` 从字符串解析出行列表——二者互为逆操作，注意 `csv.read` 接收的是字符串而非列表。
- `binascii.hexlify/unhexlify/crc32` 处理字节；`base64` / `hashlib` / `uuid` 中 `uuid4()` 直接返回 36 字符字符串，`uuid` 模块提供 `uuid1`/`uuid4`/`uuid5`（无 `uuid3`）。
- `datetime.date(...).isoformat()` 含时间部分（如 `"2026-12-27T00:00:00"`）；`statistics.median` 返回浮点。
- `collections.Counter` 需以可迭代对象初始化（如 `Counter(["a","b","a"])`），不支持 `c[k] += 1` 下标自增；空计数请用普通 `dict` 的 `d[k] = d.get(k, 0) + 1`。
- `re` 匹配对象用 `m.group(n)` 取位置分组、`m.start()`/`m.end()` 返回码点偏移；`re.compile` 返回可复用 pattern。
- `itertools` 函数返回列表（非惰性）；`heapq` 不能直接比较 tuple 元素。
- `sourcemap.SourceMap` 行列 API 为 **1-based**，`add_mapping` / `add_node` / `emit` / `to_json` / `save`。
- `quote.template` 占位符 `@{name[:filter]}`，过滤器 `:lit` `:raw` `:ident` `:json`。

## 示例（全部可运行）
- [`example/stdlib/01_sys_os_path.x`](../example/stdlib/01_sys_os_path.x)
- [`example/stdlib/02_math_random_statistics.x`](../example/stdlib/02_math_random_statistics.x)
- [`example/stdlib/03_json_csv_struct.x`](../example/stdlib/03_json_csv_struct.x)
- [`example/stdlib/04_hash_encoding.x`](../example/stdlib/04_hash_encoding.x)
- [`example/stdlib/05_time_datetime.x`](../example/stdlib/05_time_datetime.x)
- [`example/stdlib/06_functional_containers.x`](../example/stdlib/06_functional_containers.x)
- [`example/stdlib/07_sql.x`](../example/stdlib/07_sql.x)
- [`example/stdlib/08_ast_tokenize_meta.x`](../example/stdlib/08_ast_tokenize_meta.x)
- [`example/stdlib/09_peg_quote.x`](../example/stdlib/09_peg_quote.x)
- [`example/stdlib/10_framework_layer.x`](../example/stdlib/10_framework_layer.x)
- [`example/stdlib/11_sql_transactions.x`](../example/stdlib/11_sql_transactions.x)
- [`example/stdlib/12_re_collections.x`](../example/stdlib/12_re_collections.x)
- [`example/stdlib/13_datetime_uuid.x`](../example/stdlib/13_datetime_uuid.x)
