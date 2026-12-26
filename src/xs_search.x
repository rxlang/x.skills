# xs_search.x — 全局搜索：跨 skills / example / Practical 全文检索
import os
import re
import xs_core

DEFAULT_EXTS = [".md", ".x", ".json", ".sh", ".vue", ".js", ".css"]

def parse_args(args):
    opt = {"in": "", "ext": "", "limit": 80, "ignore_case": True, "files_only": False}
    pos = []
    i = 0
    while i < len(args):
        a = args[i]
        if a.startswith("--in="): opt["in"] = a[5:]
        elif a.startswith("--ext="): opt["ext"] = a[6:]
        elif a.startswith("--limit="): opt["limit"] = int(a[8:])
        elif a == "--case": opt["ignore_case"] = False
        elif a == "--files": opt["files_only"] = True
        elif a == "-i": opt["ignore_case"] = True
        else: pos.append(a)
        i += 1
    return pos, opt

def search(root, keyword, opt):
    exts = None
    if opt["ext"] != "":
        exts = opt["ext"].split(",")
        cleaned = []
        for e in exts:
            e = e.strip()
            if e != "": cleaned.append(e if e.startswith(".") else "." + e)
        exts = cleaned
    else:
        exts = DEFAULT_EXTS
    where = opt["in"]
    if where == "":
        paths = xs_core.all_files(root, exts)
    elif where in xs_core.SECTIONS or where.startswith(where + "/"):
        paths = xs_core.files_in(root, where, exts)
    elif os.isdir(where):
        paths = xs_core.all_files(where, exts)
    else:
        paths = xs_core.all_files(root, exts)

    flags = re.IGNORECASE if opt["ignore_case"] else 0
    rx = re.compile(keyword, flags)
    hits = 0
    file_hits = 0
    limit = opt["limit"]
    for p in paths:
        full = xs_core.join(root, p)
        text = xs_core.read_text(full)
        if text == None: continue
        lines = text.splitlines()
        printed = False
        ln = 0
        for line in lines:
            ln += 1
            m = rx.search(line)
            if m == None: continue
            if opt["files_only"]:
                if not printed:
                    print(p)
                    printed = True
                hits += 1
                break
            if hits >= limit:
                print(f"... 已达 --limit={limit}，结果被截断")
                return hits, file_hits
            s = line.strip()
            if len(s) > 220: s = s[:220] + "..."
            print(f"{p}:{ln}: {s}")
            hits += 1
            printed = True
        if printed: file_hits += 1
    return hits, file_hits

def run(args):
    pos, opt = parse_args(args)
    if len(pos) == 0:
        xs_core.err("search 需要关键词：xen search <关键词> [--in=skills|example|Practical] [--ext=.x,.md] [--limit=N] [--case]")
        return 2
    kw = " ".join(pos)
    root = xs_core.repo_root()
    try:
        hits, files = search(root, kw, opt)
    except Exception as e:
        xs_core.err("正则无效: " + str(e))
        return 1
    xs_core.info(f"搜索 '{kw}'：{hits} 处命中，{files} 个文件")
    return 0 if hits > 0 else 1
