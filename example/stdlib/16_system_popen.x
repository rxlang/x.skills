# 16_system_popen.x — system.popen：执行 shell 命令、错误用法提示
import system
import os

# mode="r"（默认）：读取 stdout 为 str
out = system.popen("printf hello-from-xlang")
print("stdout:", repr(out))

# os.popen 是同一个实现的别名
print("alias:", repr(os.popen("printf alias-ok")))

# mode="w"：写入 stdin，返回退出码
tmp = "/tmp/xskills_popen_demo.txt"
code = system.popen("cat > " + tmp, "w", "written by popen\n")
print("exit:", code)
print("content:", repr(system.popen("cat " + tmp)))
os.remove(tmp)

# 错误用法返回准确参数说明（来自统一用法表）
for label, fn in [
    ("缺参", lambda: system.popen()),
    ("关键字参数", lambda: system.popen(cmd="echo hi")),
    ("非法 mode", lambda: system.popen("echo hi", "x")),
]:
    try:
        fn()
    except Exception as e:
        print(label + ":", str(e))
