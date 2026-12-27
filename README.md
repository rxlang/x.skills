# x.skills — 面向 AI 的 x-lang 文档 skills

一个**标准 x-lang 项目**，同时是给 AI 看的 x-lang 知识库：结构化 skills 文档 + 覆盖语言全部特性的可运行示例 + 真实工程实战（含用 socket 写的 HTTP 服务器、fiso 跨进程通信、高级特性实战，以及纯 x-lang 编写的 Vue 3 编译器 vjs）。

## 目录

| 目录 | 用途 |
|---|---|
| [`skills/`](skills/README.md) | 面向 AI 的分模块 skill 主体（00–12），引用 `example/` 与 `Practical/` |
| [`example/`](example/README.md) | 语言特性（27）、算法（13）、标准库（13）、非标准库 fiso/openssl/socket（8），共 61 个可运行示例 |
| [`Practical/`](Practical/README.md) | 实战工程：`socket-server`、`fiso-ipc`、`advanced-features`、`vjs`，以及 `cases/` 12 个独立实战案例 |
| [`src/`](src/) | xlang 编写的 CLI：全局搜索、目录导航、引用校验、索引生成、统计、运行示例 |
| [`x.json`](x.json) | 标准 xlang 项目清单（`scripts` 注册 `xen skills` / `xen search` 等快捷指令） |
| [`Makefile`](Makefile) | 可选把 CLI 编译成 `xen cmd` 全局注册指令（`make register`） |

## 快速开始

```sh
# 1) CLI 帮助（在本仓库目录）
xen skills help

# 2) 全局搜索（正则，默认忽略大小写）
xen skills search "match/case"
xen skills search "ffi" --in=example --ext=.x
xen search "反射"                       # x.json scripts 快捷指令

# 3) 按主题读 skill 文档
xen skills list skills
xen skills show 04-oop

# 4) 校验文档引用的示例路径是否存在
xen skills check

# 5) 运行任意一个示例
xen skills run example/language/01_lexical_literals.x
```

也可把 CLI 注册为真正的全局指令（从任意目录调用）：

```sh
make register
export XSKILLS_HOME=/path/to/x.skills
xen skills search "concept"
```

## 依赖

- `xen`（x-lang 工具链）：<https://github.com/rxlang/x-lang>
- 非标准库示例与实战需要安装三个原生包（本仓库只覆盖这三个）：
  ```sh
  xen add @rxlang/fiso
  xen add @rxlang/openssl
  xen add @rxlang/socket
  ```
- `Practical/vjs` 为自包含项目，纯 x-lang，无需 nodejs/npm。

## 示例与实战验证

所有 `example/` 示例与 `Practical/` 脚本均已通过 `xen run` 实机验证；`Practical/vjs` 另带 `xen selftest` 编译器自身回归。
