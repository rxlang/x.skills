# xs_catalog.x — 目录导航：list / show / find / stats / check / index
import os
import re
import xs_core

def skill_docs(root):
    out = []
    for p in xs_core.files_in(root, "skills", [".md"]):
        out.append(p)
    return out

def list_items(root, sub):
    if sub == "" or sub == "all":
        for sec in xs_core.SECTIONS:
            list_items(root, sec)
        return 0
    if sub not in xs_core.SECTIONS and not sub.startswith("skills/") and not sub.startswith("example/") and not sub.startswith("Practical/"):
        xs_core.err("未知分区: " + sub + "（可选 skills / example / Practical / all）")
        return 2
    paths = xs_core.files_in(root, sub)
    xs_core.info(f"=== {sub}（{len(paths)} 文件）===")
    for p in paths:
        print("  " + p)
    return 0

def show_skill(root, query):
    docs = skill_docs(root)
    matched = []
    for p in docs:
        base = os.path.basename(p)
        if query in p or query in base or query in os.path.dirname(p):
            matched.append(p)
    if len(matched) == 0:
        # 按标题模糊匹配
        for p in docs:
            txt = xs_core.read_text(xs_core.join(root, p))
            if txt != None and query.lower() in txt[:600].lower():
                matched.append(p)
    if len(matched) == 0:
        xs_core.err("找不到 skill: " + query)
        return 1
    if len(matched) > 1:
        xs_core.info(f"匹配到 {len(matched)} 篇，精确路径优先：")
        for p in matched: print("  " + p)
        # 优先 SKILL.md 且名字最短者
        matched.sort(key=lambda s: (0 if os.path.basename(s) == "SKILL.md" else 1, len(s)))
    p = matched[0]
    txt = xs_core.read_text(xs_core.join(root, p))
    xs_core.info("--- " + p + " ---")
    print(txt)
    return 0

def find_names(root, args):
    kw = " ".join(args)
    if kw == "":
        xs_core.err("find 需要文件名关键词")
        return 2
    paths = xs_core.all_files(root)
    hits = []
    for p in paths:
        if kw.lower() in p.lower(): hits.append(p)
    for p in hits: print(p)
    xs_core.info(f"找到 {len(hits)} 个匹配路径")
    return 0 if len(hits) > 0 else 1

def stats(root):
    paths = xs_core.all_files(root)
    total_lines = 0
    by = {}
    for p in paths:
        sec = p.split("/")[0]
        if sec not in by: by[sec] = [0, 0]
        by[sec][0] += 1
        txt = xs_core.read_text(xs_core.join(root, p))
        n = 0 if txt == None else len(txt.splitlines())
        by[sec][1] += n
        total_lines += n
    xs_core.info(f"x.skills 统计：{len(paths)} 文件，{total_lines} 行")
    for sec in sorted(list(by.keys())):
        print("  " + sec + "  " + str(by[sec][0]) + " 文件  " + str(by[sec][1]) + " 行")
    return 0

def check_refs(root):
    # 扫描 skills/**/*.md 中引用的 example/... 与 Practical/... 路径，确认存在
    docs = skill_docs(root)
    rx = re.compile(r"(?:example|Practical)/[A-Za-z0-9_./-]+")
    missing = []
    total = 0
    for p in docs:
        txt = xs_core.read_text(xs_core.join(root, p))
        if txt == None: continue
        for hit in re.findall(rx, txt):
            ref = hit.rstrip(".,);:").rstrip("/")
            if ref.endswith(".md") or ref.endswith(".x") or ref.endswith(".json"):
                total += 1
                if not os.path.exists(xs_core.join(root, ref)):
                    missing.append(p + " -> " + ref)
    if len(missing) > 0:
        xs_core.err(f"发现 {len(missing)} 个失效引用（共检查 {total} 处）：")
        for m in missing: print("  " + m)
        return 1
    xs_core.info(f"引用校验通过：{total} 处 example/Practical 引用均存在")
    return 0

def build_index(root):
    lines = ["# x.skills 索引", "", "> 由 `xen skills index` 自动生成。", ""]
    lines.append("## Skills")
    lines.append("")
    for p in skill_docs(root):
        txt = xs_core.read_text(xs_core.join(root, p))
        title = os.path.basename(p)
        if txt != None:
            for l in txt.splitlines():
                if l.startswith("# "):
                    title = l[2:].strip()
                    break
        lines.append(f"- [{title}]({p})")
    lines.append("")
    lines.append("## Example")
    lines.append("")
    for p in xs_core.files_in(root, "example", [".x"]):
        lines.append(f"- `{p}`")
    lines.append("")
    lines.append("## Practical")
    lines.append("")
    for p in xs_core.files_in(root, "Practical", [".md", ".x"]):
        if p.startswith("Practical/vjs/vue.runtime") or p.count("/") > 3: continue
        lines.append(f"- `{p}`")
    out = "\n".join(lines) + "\n"
    xs_core.write_text(xs_core.join(root, "skills", "INDEX.md"), out)
    xs_core.info(f"已生成 skills/INDEX.md（{len(lines)} 行）")
    return 0
