# xs_core.x — x.skills CLI 公共底座：路径、遍历、文件读写与输出
import os
import sys

SECTIONS = ["skills", "example", "Practical"]
SKIP_DIRS = [".git", "_x_", "node_modules", "__pycache__", ".vjs-graph"]

# 仓库根定位：优先当前目录，否则从脚本所在目录向上找（便于全局注册后从任意 cwd 调用）
def repo_root():
    if os.isfile("x.json") and os.isdir("skills") and os.isdir("example"):
        return os.getcwd()
    here = os.path.dirname(__file__)
    cand = os.path.normpath(here + "/..")
    if os.isfile(cand + "/x.json") and os.isdir(cand + "/skills"):
        return cand
    return os.getcwd()

def rel(p, root=None):
    r = root if root != None else repo_root()
    if p.startswith(r + "/"):
        return p[len(r) + 1:]
    return p

def join(root, *parts):
    p = root
    for x in parts:
        if x == "" or x == ".": continue
        if p == "" or p == ".": p = x
        elif p[len(p) - 1] == "/": p = p + x
        else: p = p + "/" + x
    return p

def read_text(p):
    if not os.isfile(p): return None
    with open(p, "r") as f:
        return f.read()

def write_text(p, s):
    with open(p, "w") as f:
        f.write(s)

def skipped(name):
    for d in SKIP_DIRS:
        if name == d: return True
    return False

def has_ext(name, exts):
    if exts == None: return True
    for e in exts:
        if name.endswith(e): return True
    return False

# 递归列出文件（相对 root 的有序路径列表）
def files_in(root, sub="", exts=None):
    base = join(root, sub) if sub != "" else root
    out = []
    def walk(dir_path):
        if not os.isdir(dir_path): return
        for n in os.listdir(dir_path):
            if skipped(n): continue
            full = join(dir_path, n)
            if os.isdir(full):
                walk(full)
            elif os.isfile(full):
                if n.endswith(".tmp") or n.endswith(".meta"): continue
                if not has_ext(n, exts): continue
                out.append(rel(full, root))
        return
    walk(base)
    out.sort()
    return out

def all_files(root, exts=None):
    return files_in(root, "", exts)

def info(msg):
    print(msg)

def warn(msg):
    print("警告: " + msg)

def err(msg):
    print("错误: " + msg)
