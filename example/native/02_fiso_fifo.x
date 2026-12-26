# 非标准库 @rxlang/fiso：命名管道 FIFO（跨进程字节流）
import fiso
import os

path = "/tmp/x_skills_demo.fifo"
if os.path.exists(path): os.unlink(path)
fiso.mkfifo(path, 420)      # 0600
try:
    rf = fiso.fifo_open(path, "r", True)          # 非阻塞打开读端
    wf = fiso.fifo_open(path, "w", False, 2000)   # 2 秒内等读端就绪
    fiso.write_all(wf, "fifo-payload")
    got = fiso.read(rf, 1024, 1000)
    assert got.decode() == "fifo-payload"
    fiso.close(rf); fiso.close(wf)
finally:
    os.unlink(path)
print("02_fiso_fifo OK")
