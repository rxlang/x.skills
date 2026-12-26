# fiso-ipc/producer.x — 跨进程通信之生产者（FIFO + 管道）
# 运行：先 xen run consumer.x，再 xen run producer.x（两个独立 xen 进程）
import fiso
import os

FIFO = "/tmp/x_skills_ipc.fifo"
if not os.path.exists(FIFO):
    fiso.mkfifo(FIFO, 420)

# 写端等待读端就绪（最多 5 秒），随后发送 3 条消息
wf = fiso.fifo_open(FIFO, "w", False, 8000)
for i in range(3):
    msg = "msg-" + str(i) + " from pid " + str(os.getpid())
    fiso.write_all(wf, msg + "\\n")
    print("produced:", msg)
fiso.close(wf)
