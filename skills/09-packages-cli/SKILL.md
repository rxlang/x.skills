# 09 包、xen CLI、ABI2、.xe 与 registry

## 何时使用
安装/发布原生包、打包 `.xe`、动态加载 `.so`、配置 CI 多平台产物。

## 核心规则
- `xen add @rxlang/<name>[@ver]`：从 registry 取版本详情，按当前平台选源（当前平台单平台包 → `platform=any` → 旧格式），校验 sha256 后安装到 `$X_HOME/module/<name>`；`--local` 装到 `.x/module`。
- `xen install <file.xe>`：安装本地 `.xe`，对 C++ 扩展**硬校验**当前平台 `.so`；`xen pack build` / `xen pack . --single-platform=<arch>` 打单平台或多平台包。
- `xen search` / `xen info` / `xen list` / `xen remove` / `xen publish` / `xen update`（自更新 bionic/glibc 二进制）/ `xen cmd register|list|remove`。
- **ABI 2**：C++ 扩展用 `XEN_EXPORT_FN(module, name)` 导出，`lax_extension_register` 注册；`.xe` 内按 `c++/<arch>/<name>.so` 存放，导出面由 `src/export.x` 提供。
- `ffi.load(path)` 运行时 `dlopen` 任意 ABI2 `.so` 并返回模块对象；`ffi.loaded()` 列出已加载句柄；**禁止 `ffi.unload`** 以避免悬空函数指针。
- 六平台：`x86_64 x86 aarch64 armv7 aarch64-bionic armv7-bionic`。`xen add` 若发现 urls 含平台化产物却无当前平台，会在下载前报错并列出可用平台。

## 示例
- [`example/language/20_modules_imports.x`](../example/language/20_modules_imports.x)
- [`example/language/21_ffi.x`](../example/language/21_ffi.x)

## 实战
- [`Practical/socket-server/`](../Practical/socket-server/)、[`Practical/vjs/x.json`](../Practical/vjs/x.json)

## 参考
- `x-lang/docs/api/CLI.md`、`x-lang/docs/api/PACKAGES.md`、`x-lang/docs/REGISTRY_PROTOCOL.md`
