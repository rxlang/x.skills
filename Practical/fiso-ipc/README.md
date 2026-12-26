# fiso-ipc — 用 @rxlang/fiso 做跨进程通信

真实两个 `xen` 进程通过命名管道（FIFO）传递消息；另附共享内存 + 命名信号量示例。

```sh
xen add @rxlang/fiso
xen run Practical/fiso-ipc/consumer.x &   # 终端 A（或后台运行）
xen run Practical/fiso-ipc/producer.x     # 终端 B
xen run Practical/fiso-ipc/shm_worker.x   # 共享内存 + 信号量（glibc）
```

- `fiso.mkfifo` 创建命名管道；`fifo_open(path, "r", true)` 非阻塞打开读端，`fifo_open(path, "w", false, 5000)` 带超时等读端，避免双方互锁。
- `fiso.shm_create` / `shm_write_i64` / `shm_read_i64` + `sem_open` / `sem_wait` / `sem_post` 组合可构建高性能共享内存通道。
- **Android/Termux 限制**：bionic 无 POSIX `shm_open` 与 `mqueue`，对应函数抛 `OSError`；跨进程请用 FIFO / pipe / socket。

相关示例：[`example/native/01_fiso_pipe.x`](../../example/native/01_fiso_pipe.x) ~ [`03_fiso_shm_sem.x`](../../example/native/03_fiso_shm_sem.x)。
