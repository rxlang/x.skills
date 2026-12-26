# 00 起步：x-lang 工具链与仓库约定

## 何时使用
任何 x-lang 任务开始前（写第一段代码、做代码审查、排错、设计包结构）。

## 核心事实
- **解释器/工具链命令是 `xen`**，源码文件后缀 `.x`，IR 缓存 `.e` 落在源码旁的 `_x_/`（路径 + mtime + size 指纹）。
- 语言定位：动态类型、Python 风格语法 + 泛型/concept/联合类型运行时约束 + 原生 C++ ABI 2 扩展 + JIT。
- **项目形态**：`x.json`（应用，含 `entry` 与 `scripts`）或 `x.mod.json`（可发布模块，含 `export` / `cxx`）。
- `scripts` 中的 `.x` 路径会被 `xen <script名> [参数...]` 直接派发为 `xen run ...`，即 npm 式全局脚本；C++ 扩展可用 `xen cmd register <name> <so>` 注册真正的全局指令。
- 平台名：`x86_64` `x86` `aarch64` `armv7` + bionic 版 `aarch64-bionic` `armv7-bionic`（Android/Termux）。bionic 与 glibc 的 `.so` 不通用。
- 仓库自身也是标准 xlang 项目：`x.json` 的 `entry` 是 `src/xskills.x`，`src/` 下是 xlang 编写的 CLI。

## CLI 导航（本仓库）
```sh
xen skills help                 # 完整帮助
xen skills list                 # 列出 skills / example / Practical
xen skills show 04-oop          # 打印指定 SKILL.md
xen skills search "match"       # 全局搜索（正则，默认忽略大小写）
xen skills search "ffi" --in=example --ext=.x
xen skills find vjs             # 按文件名查找
xen skills check                # 校验 skills 文档中引用的 example/Practical 路径
xen skills stats                # 文件/行数统计
xen skills index                # 生成 skills/INDEX.md
xen skills run example/language/01_lexical_literals.x
```
`x.json` 还注册了 `xen search` / `xen list` / `xen show` / `xen check` / `xen stats` / `xen find` 快捷指令；
`make register` 可把 `src/cmd/xskills_cmd.cpp` 编译出的薄壳注册为 `xen cmd` 全局指令（支持 `XSKILLS_HOME` 指定仓库根）。

## 引用示例
- 项目清单：[`x.json`](../x.json)
- CLI 入口：[`src/xskills.x`](../src/xskills.x)、[`src/xs_core.x`](../src/xs_core.x)
- 最小 x 程序：[`example/language/01_lexical_literals.x`](../example/language/01_lexical_literals.x)
