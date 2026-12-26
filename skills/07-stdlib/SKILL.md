# 07 标准库（35 模块，满血版）

## 何时使用
文件/系统、数据编码、正则、数据库、元编程、解析与插件框架。

## 模块清单
| 组 | 模块 |
|---|---|
| 系统/IO | `sys` `os`（含 `os.path` 与 `os.walk`） `pathlib` `shutil` `time` `datetime` |
| 数值/随机 | `math` `random` `statistics` `heapq` `bisect` |
| 数据/编码 | `json` `csv` `struct` `string` `textwrap` `base64` `binascii` `hashlib` `uuid` `urllib.parse` |
| 文本 | `re`（`DOTALL`/`IGNORECASE`/`MULTILINE`，偏移为码点） |
| 函数/容器 | `collections`（`Counter`/`deque`） `itertools`（返回列表） `functools`（`reduce`/`partial`） |
| 数据库 | `sql`（内嵌 SQLite 3.49：`open`/`exec`/`query`/`prepare`） `registry`（类 Windows 注册表） |
| 元编程 | `ast`（`parse`/`dump`/`walk`/`NodeVisitor`/`register_grammar`） `tokenize` |
| 解析/生成 | `peg`（解析组合子） `quote`（准引用/codegen） `sourcemap`（Source Map v3） |
| 框架层 | `cordis` `util.ServiceLoader` `proxy` `buildgraph` / `incremental` |

## 关键约定
- `os.path` 既是扁平别名（`os.path_join`）也是子命名空间（`os.path.join`），`import os.path` 同样可用。
- `csv.read(text)` / `csv.write(rows)` 直接处理字符串；`binascii.hexlify/unhexlify/crc32`。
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
