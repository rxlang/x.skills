# 19 并发：go / chan / select / Lock（一次性进程）
import time

ch = make(chan int, 4)
def producer():
    for i in range(4):
        ch <- i
    ch <- None

go producer()
collected = []
for i in range(4):
    v = <-ch
    collected.append(v)
assert collected == [0, 1, 2, 3]

# select 多路复用
a, b = make(chan str, 1), make(chan str, 1)
a <- "A"
b <- "B"
got = None
select:
    case v := <-a:
        got = v
    case v := <-b:
        got = v
assert got != None

# Lock 保护共享状态
lk = Lock()
counter = [0]
def worker():
    for _ in range(50):
        lk.acquire()
        try:
            counter[0] += 1
        finally:
            lk.release()
tasks = [go worker() for _ in range(4)]
for t in tasks: t.join()
assert counter[0] == 200
print("19_concurrency OK")
