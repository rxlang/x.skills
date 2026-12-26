# vjs_util.x — I/O / 字符串 / 诊断
# 原子写：临时文件 + rename，半写产物不会对外可见。
# 只放语言没有的组合逻辑；str.join / str.startswith / str.splitlines 等一律直接用语言自带。
import os, re

class VjsError(Exception):
    def __init__(self, msg):
        self.message = msg

def die(msg):
    raise VjsError(msg)

def read_text(p):
    if not os.isfile(p): die("vjs: 找不到 " + p)
    with open(p, "r") as f: return f.read()

def write_atomic(p, text):
    tmp = p + ".tmp"
    with open(tmp, "w") as f:
        f.write(text)
    os.rename(tmp, p)

def stem(p):
    return os.path.splitext(os.path.basename(p))[0]

def clean_ws(s):
    return re.sub(r"\s+", " ", s).strip()

def indent(text, n):
    pad = ""
    for i in range(n): pad = pad + " "
    return "\n".join(pad + l for l in text.split("\n"))

def js_quote(s):
    return "\"" + s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n") + "\""

def rewrite_vue_imports(text):
    """模块图把 .vue 依赖编成了 .js，import 说明符跟着改"""
    return text.replace(".vue\"", ".js\"").replace(".vue'", ".js'")
