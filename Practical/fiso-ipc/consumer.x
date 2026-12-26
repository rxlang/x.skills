# fiso-ipc/consumer.x — 跨进程通信之消费者（FIFO 非阻塞打开 + 行读取）
import fiso
import os

FIFO = "/tmp/x_skills_ipc.fifo"
if not os.path.exists(FIFO):
    fiso.mkfifo(FIFO, 420)
rf = fiso.fifo_open(FIFO, "r", True)
print("consumer ready (pid " + str(os.getpid()) + "), waiting for messages...")

buf = ""
got = []
for _ in range(80):   # 轮询最多 40 秒，等待生产者进程
    chunk = fiso.read(rf, 1024, 500)
    if chunk != None and len(chunk) > 0:
        buf += chunk.decode()
        while "\\n" in buf:
            line, buf = buf.split("\\n", 1)
            got.append(line)
            print("consumed:", line)
        if len(got) >= 3: break
fiso.close(rf)
assert len(got) == 3
print("IPC done:", len(got), "messages")
