# 09 包、xen CLI、ABI2、.xe 与 registry

## 何时使用
安装/发布原生包、打包 `.xe`、动态加载 `.so`、配置 CI 多平台产物。

## 核心规则
- **import 语法**：`import 模块[.子模块]` / `from 模块 import 名字` / `from . import 子模块`；Swift 风格选择性导入 `import [import-kind] 模块名.符号名`（`kind` ∈ `class`/`struct`/`enum`/`protocol`/`interface`/`concept`/`func`/`var`/`let`/`typealias`，只绑定符号并运行时校验种类，不符抛 `ImportError`，支持 `as` 与多级模块路径）；`import [import-kind]` 后没有 `模块名.符号名` 时按同名包导入（`import struct` 仍为内置 `struct` 模块，`import class` 导入名为 `class` 的包），支持 `;` 分隔语句。
- `fiso` / `socket` / `openssl` 已与 `xen` 一体编译成内置标准库，无需 `xen add`；其余第三方包使用 `xen add`。
- `xen add @rxlang/<name>[@ver]`：从 registry 取版本详情，按当前平台选源（当前平台单平台包 → `platform=any` → 旧格式），校验 sha256 后安装到 `$X_HOME/module/<name>`；`--local` 装到 `.x/module`。
- **下载器与自定义逻辑**：下载链为 `.x/d/d.x`（仅哈希变化且用户确认后启用）→ `wget` → `curl` → 内置下载器；镜像/Gitee 源/下载器优先级由 `.x/d/d.json` 配置（覆盖 `$X_HOME/d/d.json`），可用 `XEN_MIRRORS` 等环境变量临时覆盖。
- `xen install <file.xe>`：安装本地 `.xe`，对 C++ 扩展**硬校验**当前平台 `.so`；`xen pack build` / `xen pack . --single-platform=<arch>` 打单平台或多平台包。
- `xen search` / `xen info` / `xen list` / `xen remove` / `xen publish` / `xen update`（自更新 bionic/glibc 二进制）/ `xen cmd register|list|info|remove`；`xen help [-p <n> | -l [关键词] | <key>]` 查分页命令表、统一用法表条目（命令 / 语法如 `macro` `extend` `attr` `conflict` / 模块函数 / `fiso.*` 等原生签名）。
- **语言级全局指令**：脚本顶层写 `xen_cmd "name" "说明":` + 缩进块，运行该脚本即注册进 `$X_HOME/cmds.json`，任意目录 `xen <name>` 可派发，指令体拿到 `args` 与 `sys.argv`；派发时 `__name__` 为指令名（非 `"__main__"`）。与 C++ 扩展指令同表，可用内置 `cmd` 模块（`cmd.list/info/exists/remove/registry_path`）或 `xen cmd` 管理；扩展 ABI 3 的 `lax_command_*` 亦可访问。
- **ABI 2**：C++ 扩展用 `XEN_EXPORT_FN(module, name)` 导出，`lax_extension_register` 注册；`.xe` 内按 `c++/<arch>/<name>.so` 存放，导出面由 `src/export.x` 提供。
- `ffi.load(path)` 运行时 `dlopen` 任意 ABI2 `.so` 并返回模块对象；`ffi.loaded()` 列出已加载句柄；**禁止 `ffi.unload`** 以避免悬空函数指针。
- 六平台：`x86_64 x86 aarch64 armv7 aarch64-bionic armv7-bionic`。`xen add` 若发现 urls 含平台化产物却无当前平台，会在下载前报错并列出可用平台。

## 自定义下载器 `.x/d/d.x`

`.x/d/d.x` 默认只有注释，哈希作为「未改动」基线；改过之后下次 `xen add` / `xen update` 会询问 `(y/n)`，同意后同哈希自动启用，失败自动回退 `wget` → `curl` → 内置下载器。`d.json` 可配镜像/Gitee/下载器优先级。

`xen add` / `xen update` 下载在 TTY 下显示进度条（百分比 / 已下载与总大小 / 速度 / 剩余时间，未知大小显示转圈 + 字节 + 速度），非 TTY 静默；`XEN_PROGRESS=0` / `XEN_NO_PROGRESS=1` 关闭，`XEN_PROGRESS=1` 强制显示。下载途中 Ctrl+C 立即取消并清理临时文件（不再切镜像/下载器），退出码 `130`；再按一次才强制结束。

`d.x` 由 `xen run <d.x> <输出路径> <url1> [url2 ...]` 调用，环境变量 `XEN_DL_OUT` / `XEN_DL_URLS` / `XEN_DL_SHA256` / `XEN_DL_MIRRORS`。最小可用模板（纯内置库、带 sha256 校验）：

```python
import os, sys, socket, hashlib

out = os.getenv("XEN_DL_OUT") or sys.argv[1]
urls = sys.argv[2:]
if not urls:
    urls = [u for u in (os.getenv("XEN_DL_URLS") or "").split(" ") if u]
sha = os.getenv("XEN_DL_SHA256") or ""

hit = False
for url in urls:
    try:
        r = socket.http_request("GET", url, {}, "", 30000)
        body = r["body"]                       # bytearray
        if not r["ok"]: continue
        if sha and hashlib.sha256(body).hexdigest().lower() != sha.lower(): continue
        with open(out, "wb") as f: f.write(body)   # 写原始字节
        hit = True
        break
    except Exception:
        continue
if not hit:
    sys.exit(1)                                # 非 0 → 回退内置下载链
```

- 二进制文件 `open(..., "rb").read()` 返回 `bytearray`，可直接 `.decode()`；`str.decode()` 也是幂等的。文本模式（默认 / `"r"`）严格按 UTF-8 解码，读非 UTF-8 文件抛 `UnicodeDecodeError`（含字节偏移与首字节），不会静默产出乱码。
- 想并发抢镜像可用 `go` + `make(chan str, len(urls))`；也可在 `d.x` 里调外部下载器（如 `aria2c`）写同一个 `out`。

## 示例
- [`example/stdlib/14_custom_downloader.x`](../example/stdlib/14_custom_downloader.x)（d.x 完整模板 + 本地 HTTP 自测）
- [`example/language/20_modules_imports.x`](../example/language/20_modules_imports.x)
- [`example/language/21_ffi.x`](../example/language/21_ffi.x)

## 实战
- [`Practical/socket-server/`](../Practical/socket-server/)、[`Practical/vjs/x.json`](../Practical/vjs/x.json)

## 参考
- `x-lang/docs/api/CLI.md`、`x-lang/docs/api/PACKAGES.md`、`x-lang/docs/REGISTRY_PROTOCOL.md`
