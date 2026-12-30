# 21 ffi：动态加载 ABI2 .so（ffi.load / ffi.loaded），无需 xen add
import ffi
import os

# 优先加载本地已安装的 socket 原生扩展；也可用任意 ABI2 .so 路径
cands = []
for base in [os.getcwd() + "/.x/module/socket/c++/", os.getenv("HOME", "") + "/.x/module/socket/c++/"]:
    for arch in ["x86_64", "aarch64", "armv7", "aarch64-bionic", "armv7-bionic", "x86"]:
        cands.append(base + arch + "/socket.so")
lib = None
for p in cands:
    if os.path.isfile(p):
        lib = ffi.load(p)
        break
if lib != None:
    assert callable(getattr(lib, "version", None))
    print("21_ffi OK: " + lib.version() + ", loaded=" + str(len(ffi.loaded())))
else:
    print("21_ffi SKIP（未找到兼容 ABI2 的第三方 .so；内置库已无需 ffi.load）")
