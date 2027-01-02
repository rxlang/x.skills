# 00 起步：x-lang 工具链与仓库约定

## 何时使用
任何 x-lang 任务开始前（写第一段代码、做代码审查、排错、设计包结构）。

## 核心事实
- **解释器/工具链命令是 `xen`**，源码文件后缀 `.x`，IR 缓存 `.e` 落在源码旁的 `_x_/`（路径 + mtime + size 指纹）。
- 语言定位：动态类型、Python 风格语法 + 泛型/concept/联合类型运行时约束 + 原生 C++ ABI 2 扩展 + JIT。
- **项目形态**：`x.json`（应用，含 `entry` 与 `scripts`）或 `x.mod.json`（可发布模块，含 `export` / `cxx`）。
- `scripts` 中的 `.x` 路径会被 `xen <script名> [参数...]` 直接派发为 `xen run ...`，即 npm 式项目脚本；真正的全局指令用脚本顶层的 `xen_cmd "name" "说明":` + 缩进块注册（任意目录 `xen <name>` 可达），无需 C++ 扩展；C++ 扩展仍可用 `xen cmd register <name> <so>`，两者共用 `$X_HOME/cmds.json`，由 `cmd` 模块与 `xen cmd list|info|remove` 管理。
- 平台名：`x86_64` `x86` `aarch64` `armv7` + bionic 版 `aarch64-bionic` `armv7-bionic`（Android/Termux）。bionic 与 glibc 的 `.so` 不通用。
- 内置模块口径：**45 个内置模块名**（43 个顶层 + `os.path` / `urllib.parse` 2 个子模块名），含与 `xen` 一体编译的 `fiso` / `socket` / `openssl`。
- 语言新特性：属性元表（`@route`/`@inject`/`@serialize`/`@meta`/`@attr`）、编译期卫生宏（`macro`）、扩展方法与 UFCS（`extend Type:` / `x.f(...)`）、表达式化语法（块 `if`/`when`/`try`、后缀 `unless`/`until`、管道 `|>`、Swift 属性/`by` 委托/`extension` 名义新类型、类型类）与内核 `app` 响应式原语，用法可查 `xen help macro|extend|attr|ufcs|conflict|unless|pipe|extension|functype|app`。排错先查 [15-boundaries](15-boundaries/SKILL.md)。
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

# 工具链统一用法表（命令 / 语法 / 模块.函数）
xen help                # 分页命令表
xen help macro          # 语法详解（也支持 extend / attr / ufcs / conflict / system.popen）
xen help -l 关键词       # 列出用法表条目
xen list / xen remove   # 本地已装包列表 / 卸载
```
`x.json` 注册了 `xen setup`（安装全局指令）及项目内入口；在仓库目录执行 `xen setup` 后，
`src/xs_cmd.x` 里的原生 `xen_cmd` 会把 `skills` / `show` / `check` / `stats` / `find` 注册成全局指令，任意目录可用。
注意 `xen search` / `xen list` 是 xen 内置命令（包检索 / 已装包列表），文档检索统一走 `xen skills search` / `xen skills list`。

## 引用示例
- 项目清单：[`x.json`](../x.json)
- CLI 入口：[`src/xskills.x`](../src/xskills.x)、[`src/xs_cmd.x`](../src/xs_cmd.x)、[`src/xs_core.x`](../src/xs_core.x)
- 最小 x 程序：[`example/language/01_lexical_literals.x`](../example/language/01_lexical_literals.x)
