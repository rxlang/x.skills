# 08 并发：go / chan / select / Lock

## 何时使用
一次性进程内并发、生产者-消费者、IO 复用、共享状态保护。

## 核心规则
- `go f()` / `go f(args)` 启动 goroutine，返回 `task`：`join()` 等待并取结果（子线程异常在此重抛）、`done()` 查询完成。
- 通道：`ch = make(chan int, 4)`；发送 `ch <- v`，接收 `<-ch`；`try_send` / `try_recv` 非阻塞。
- `for x in ch:` 可直接迭代通道（阻塞 `recv`，直到 `ch.close()` 且缓冲空时结束）；`ch` 也提供 `send` / `recv` / `try_send` / `try_recv` / `close` / `__len__` 方法。
- `select:` 多路复用：`case v := <-ch:`（接收并绑定）、`case <-ch:`（接收不绑定）、`case ch <- v:`（发送）、`default:`。
- `Lock()` 提供 `acquire()` / `release()` / `try_acquire()`；**不是上下文管理器**，用 `try/finally` 保证释放。
- x-lang 是一次性进程：goroutine 随主进程结束，不常驻。

## 已知坑
- `chan(4)` 不是通道构造器，必须 `make(chan int, 4)`。
- `lock` 无 `__enter__`，不能 `with lk:`。
- `select:` 后每行 `case ...:` 需缩进块，单行写法要换行缩进。

## 示例
- [`example/language/19_concurrency.x`](../example/language/19_concurrency.x)
- [`example/stdlib/15_named_groups_csv_counter.x`](../example/stdlib/15_named_groups_csv_counter.x)（`for x in ch` 迭代通道）

## 实战
- [`Practical/socket-server/`](../Practical/socket-server/)（并发请求处理）
