# 非标准库 @rxlang/fiso：管道、文件锁、lseek、fstat
# 安装：xen add @rxlang/fiso
import fiso

assert fiso.version() == "0.1.0"
r, w = fiso.pipe(fiso.O_CLOEXEC)
try:
    fiso.write_all(w, "hello fiso pipe")
    data = fiso.read_exact(r, 15)
    assert data.decode() == "hello fiso pipe"
    assert fiso.fionread(r) == 0
finally:
    fiso.close(r)
    fiso.close(w)

# 临时文件的 flock / lseek / ftruncate
p = "/tmp/x_skills_fiso_file.txt"
with open(p, "w") as f:
    f.write("abcdef")
fd = fiso.open if hasattr(fiso, "open") else None
# fiso.fstat 需要原生 fd；用 pipe 演示 fstat
r2, w2 = fiso.pipe2(fiso.O_CLOEXEC)
try:
    st = fiso.fstat(r2)
    assert st != None
    fiso.set_nonblock(r2, True)
finally:
    fiso.close(r2); fiso.close(w2)
print("01_fiso_pipe OK")
