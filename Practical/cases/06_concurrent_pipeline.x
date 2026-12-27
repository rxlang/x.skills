# cases/06_concurrent_pipeline.x — 并发流水线：go + chan + Lock 汇总
tasks = make(chan int, 12)
results = make(chan int, 8)
lk = Lock()
total = [0]

def worker():
    while True:
        x = <-tasks
        if x == None:
            break
        v = x * x
        lk.acquire()
        try:
            total[0] += v
        finally:
            lk.release()
        results <- v

ws = [go worker() for _ in range(3)]
for i in range(1, 9):
    tasks <- i
for _ in range(3):
    tasks <- None
for t in ws: t.join()

got = []
for _ in range(8):
    got.append(<-results)
assert sorted(got) == [1, 4, 9, 16, 25, 36, 49, 64]
assert total[0] == 204
print("06_concurrent_pipeline OK: sum=" + str(total[0]))
