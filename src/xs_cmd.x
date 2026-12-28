# xs_cmd.x — 用 xlang 原生 `xen_cmd` 注册 x.skills 全局指令
#
# 安装：在仓库目录执行 `xen setup`（等价 `xen run src/xs_cmd.x`），
# 注册后任意目录可直接用 `xen skills ...` 及下列快捷指令，无需编译 C++ 扩展。
# 注意：xen search / xen list 是 xen 内置命令（包检索 / 已装包列表），内置优先，
# 因此本仓库的检索统一走 `xen skills search` / `xen skills list`。
# 指令体里 args 是指令名之后的参数，sys.argv[0] 是指令名本身；
# 派发模式下 __name__ 不是 "__main__"，因此本文件顶层不会重复执行 CLI 主入口。
import sys
import xskills

xen_cmd "skills" "x.skills 全局搜索与文档导航":
    sys.exit(xskills.main(["skills"] + args))

xen_cmd "show" "x.skills 输出指定 SKILL.md":
    sys.exit(xskills.main(["skills", "show"] + args))

xen_cmd "check" "x.skills 校验文档里的示例引用":
    sys.exit(xskills.main(["skills", "check"] + args))

xen_cmd "stats" "x.skills 统计文件数与行数":
    sys.exit(xskills.main(["skills", "stats"] + args))

xen_cmd "find" "x.skills 按文件名片段查找":
    sys.exit(xskills.main(["skills", "find"] + args))
