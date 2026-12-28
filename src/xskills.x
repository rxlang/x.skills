# xskills.x — x.skills 的 xlang CLI 入口（标准 xlang 项目）
# 项目内通过 x.json scripts 派发；全局指令由 src/xs_cmd.x 的原生 xen_cmd 注册
# （在仓库目录执行 `xen setup` 即可安装）。
import os
import sys
import xs_core
import xs_search
import xs_catalog

USAGE = """x.skills CLI — 面向 AI 的 x-lang docs skills 导航与检索

用法:
  xen skills <command> [args...]
  xen skills                       # 打印本帮助
  xen skills help                  # 打印本帮助
  xen skills list [skills|example|Practical|all]
  xen skills show <skill 名/路径>   # 输出指定 SKILL.md 正文
  xen skills search <关键词> [选项] # 全局搜索（regex）
       --in=skills|example|Practical|<目录>
       --ext=.x,.md,.json          # 限定扩展名
       --limit=N                   # 最多输出 N 条（默认 80）
       --case                      # 区分大小写（默认忽略）
       --files                     # 只列命中文件名
  xen skills find <文件名片段>      # 按路径/文件名查找
  xen skills check                 # 校验 skills 文档里的 example/Practical 引用
  xen skills stats                 # 统计文件数与行数
  xen skills index                 # 生成 skills/INDEX.md
  xen skills run <example.x> [args]# 运行示例（转发 xen run）

全局安装：在仓库目录执行 `xen setup`（即 xen run src/xs_cmd.x），
用 xlang 原生 xen_cmd 注册 xen skills / show / check / stats / find，
之后在任意目录都可直接调用；x.json scripts 同时提供项目内入口。
（xen search / xen list 为 xen 内置命令，包检索与列表请用 xen skills search / list。）
"""

def run_example(root, args):
    if len(args) == 0:
        xs_core.err("run 需要示例路径：xen skills run example/language/01_basics.x")
        return 2
    p = args[0]
    if not os.path.isfile(p):
        p = xs_core.join(root, p)
    if not os.path.isfile(p):
        xs_core.err("找不到示例: " + args[0])
        return 1
    cmd = "xen run '" + p + "'"
    for a in args[1:]:
        cmd += " '" + a + "'"
    return 0 if os.system(cmd) == 0 else 1

def main(argv):
    cmd = argv[1] if len(argv) > 1 else "help"
    args = argv[2:]
    if cmd == "help" or cmd == "--help" or cmd == "-h":
        print(USAGE)
        return 0
    if cmd == "list" or cmd == "ls": return xs_catalog.list_items(xs_core.repo_root(), args[0] if len(args) > 0 else "all")
    if cmd == "show":
        if len(args) == 0:
            xs_core.err("show 需要 skill 名：xen skills show 04-oop")
            return 2
        return xs_catalog.show_skill(xs_core.repo_root(), args[0])
    if cmd == "search" or cmd == "grep": return xs_search.run(args)
    if cmd == "find": return xs_catalog.find_names(xs_core.repo_root(), args)
    if cmd == "stats": return xs_catalog.stats(xs_core.repo_root())
    if cmd == "check": return xs_catalog.check_refs(xs_core.repo_root())
    if cmd == "index": return xs_catalog.build_index(xs_core.repo_root())
    if cmd == "run": return run_example(xs_core.repo_root(), args)
    if cmd == "version" or cmd == "--version":
        print("x.skills CLI 1.0.0")
        return 0
    # 直接给关键词 → 当 search 处理（方便 xen skills <关键词>）
    return xs_search.run(argv[1:])

if __name__ == "__main__":
    sys.exit(main(sys.argv))
