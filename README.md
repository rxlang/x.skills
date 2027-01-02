# x.skills — 面向 AI 的 x-lang 文档 skills

一个**标准 x-lang 项目**，同时是给 AI 看的 x-lang 知识库：结构化 skills 文档（00–15，含语言边界与排错手册）+ 覆盖语言全部特性的可运行示例（含属性元表、卫生宏、extend/UFCS、表达式化语法与 Vue 原生响应式原语） + 真实工程实战（含用 socket 写的 HTTP 服务器、fiso 跨进程通信、高级特性实战、响应式原语当状态总线的十种用法、14 个独立案例，以及纯 x-lang 编写的 Vue 3 编译器 vjs）。

## 目录

| 目录 | 用途 |
|---|---|
| [`skills/`](skills/README.md) | 面向 AI 的分模块 skill 主体（00–15），引用 `example/` 与 `Practical/` |
| [`example/`](example/README.md) | 语言特性（38）、算法（13）、标准库（19）、内置原生库 fiso/openssl/socket（8），共 78 个可运行示例 |
| [`Practical/`](Practical/README.md) | 实战工程：`socket-server`、`fiso-ipc`、`advanced-features`、`vjs`、`app-state-bus`（响应式原语当状态总线），以及 `cases/` 14 个独立实战案例 |
| [`src/`](src/) | xlang 编写的 CLI：全局搜索、目录导航、引用校验、索引生成、统计、运行示例；`xs_cmd.x` 用原生 `xen_cmd` 注册全局指令 |
| [`x.json`](x.json) | 标准 xlang 项目清单（`scripts` 提供 `xen setup` 及 `xen skills` / `xen search` 等快捷入口） |

## 快速开始

```sh
# 1) CLI 帮助（在本仓库目录）
xen skills help

# 2) 全局搜索（正则，默认忽略大小写）
xen skills search "match/case"
xen skills search "ffi" --in=example --ext=.x
xen skills search "反射"                # 任意目录（xen_cmd 全局指令）

# 3) 按主题读 skill 文档
xen skills list skills
xen skills show 04-oop

# 4) 校验文档引用的示例路径是否存在
xen skills check

# 5) 运行任意一个示例
xen skills run example/language/01_lexical_literals.x
```

用 xlang 原生 `xen_cmd` 注册为真正的全局指令（无需 C++ 扩展，从任意目录调用）：

```sh
xen setup                      # 在仓库目录执行，等价 xen run src/xs_cmd.x
cd /tmp
xen skills search "concept"    # 任意目录可用（另注册 show/check/stats/find）
xen cmd list                   # 与 cmd 模块 / C++ 扩展指令同表管理
```

## 依赖

- `xen`（x-lang 工具链）：<https://github.com/rxlang/x-lang>
- `fiso` / `socket` / `openssl` 已收进 `xen` 内置标准库（见 [skills/10-native-libs](skills/10-native-libs/SKILL.md)），无需 `xen add`，直接 `import` 即可。
- `Practical/vjs` 为自包含项目，纯 x-lang，无需 nodejs/npm。

## 示例与实战验证

所有 `example/` 示例与 `Practical/` 脚本均已通过 `xen run` 实机验证；`Practical/vjs` 另带 `xen selftest` 编译器自身回归。
