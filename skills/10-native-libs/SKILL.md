# 10 内置原生库：fiso / openssl / socket

> `fiso`、`socket`、`openssl` 已与 `xen` 一体编译，属于**内置标准库**，直接 `import fiso` / `import socket` / `import openssl` 即可，无需 `xen add`、无需加载 `.so`，也不再经过 ABI2 扩展接口。本仓库的 `example/native/` 仅覆盖这三个原生库。
>
> 本页返回值与参数签名依据三包 `v0.1.0` 导出面实测 + `x-lang/src/native/` 源码核对整理。

## 统一约定

| 约定 | 说明 |
| --- | --- |
| **仅位置参数** | 三个内置原生库只接受位置参数，传关键字参数会抛 `TypeError` 并附准确签名；可选参数省略时必须**从前往后连续传入**，要传第 N 个可选参数就得把它前面的都传齐。全部签名可由 `xen help -l fiso|socket|openssl`、`xen help <模块.函数>` 查询（运行时参数错误取自同一张表）。 |
| **超时 `timeout_ms`** | 默认 `-1` 表示无限等待；非负超时到期时，读取/接收/等待类接口返回 `None`（`fiso.read` 的 EOF 例外，返回空 `bytes`，以此区分超时与 EOF）。 |
| **字节数据** | 二进制返回值为 `bytes` 序列（x-lang 运行时类型为 `bytearray`，可 `.decode()` 转 `str`）；`bytes` / `str` 参数互通，内部统一按字节处理。 |
| **句柄 / fd** | 所有原生 fd、mqd、shm/sem 句柄、stream/ssl 句柄都是 `int`；用完必须 `close` / `shm_close` / `stream_close` / `ssl_close` 等释放。 |
| **异常** | 系统调用失败抛 `OSError`（含 `errno`）；参数错误抛 `TypeError` / `ValueError`（附准确用法）；回调异常抛 `RuntimeError`。可用 `try / except OSError` 捕获。 |
| **参数顺序提示** | `openssl.hash` / `openssl.hash_bytes` 是 `(data, alg="sha256")`：第一参为数据、第二参为算法名。误写成 `(alg, data)` 会给出明确的顺序提示；未知算法名同时列出支持的算法与签名。 |
| **名称规范化** | `fiso` 的 POSIX `mq_*` / `sem_*` / `shm_*` 名称中的 `/` 会自动补齐（`"demo"` → `"/demo"`）。 |
| **Android/bionic 限制** | bionic 明确**不支持 System V 信号量**（`semget` / `semop` / `semctl_*`），也不支持 System V 消息队列（`msgget` / `msgsnd` / `msgrcv` / `msgctl` / `msg_stat`）、System V 共享内存（`shmget` / `shmat` / `shmctl_rm`）与 `ftok_key`；另无 POSIX `mqueue` 与 `shm_open`，`mq_*`、`shm_create`、`shm_attach`、`shm_open_fd`、`shm_unlink` 同样不可用。这些函数在 bionic 产物中保留导出面但调用时抛 `OSError`；pipe/FIFO/epoll/poll/信号/Unix socket 与 `SCM_RIGHTS`、POSIX 命名信号量（`sem_open` 等）及 `shm_map_fd` 均可用。`socket`（含 TLS）与 `openssl` 在 bionic 上完整内嵌（静态链接 OpenSSL 3）。 |

---

## `fiso` — 文件与 IPC 原语

98 个函数 + 126 个平台常量，全部为位置参数。`get_const(name)` 可按名取常量（通常直接用导出常量如 `fiso.O_CLOEXEC`）。

### 通用 fd 与事件

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `version` | `()` | `str` 包版本，如 `"0.1.0"` |
| `close` | `(fd)` | `bool`（成功 `True`） |
| `read` | `(fd, n, timeout_ms=-1)` | `bytes` 最多 `n` 字节；**超时 `None`，EOF 空 `bytes`** |
| `read_exact` | `(fd, n, timeout_ms=-1)` | `bytes` 读满 `n` 字节（EOF 提前结束返回已读部分；超时 `None`） |
| `write` | `(fd, data[, timeout_ms])` | `int` 本次写入字节数 |
| `write_all` | `(fd, data[, timeout_ms])` | 写满全部字节（返回写入字节数 / `None`，失败抛 `OSError`） |
| `fcntl` | `(fd, cmd, arg=0)` | `int` fcntl 返回值 |
| `set_nonblock` / `close_on_exec` | `(fd, enable=true)` | `bool` |
| `dup` / `dup2` | `(oldfd)` / `(oldfd, newfd)` | `int` 新 fd |
| `fstat` | `(fd)` | `dict`：`{size, mode, mtime, ino, nlink}` |
| `ftruncate` | `(fd, length)` | 截断/扩展文件或 shm（成功返回 `None`/`bool`） |
| `lseek` | `(fd, offset, whence=SEEK_SET)` | `int` 新文件偏移 |
| `flock` | `(fd, op, timeout_ms=-1)` | `bool`；`op` 为 `LOCK_SH`/`LOCK_EX`/`LOCK_UN`/`LOCK_NB`，超时 `False` |
| `fionread` | `(fd)` | `int` 内核缓冲区当前可读字节数 |
| `poll` | `(fds, timeout_ms=-1)` | `list[list[int]]`，`fds` 为 `[fd, ...]` 或 `[[fd, events], ...]`，返回就绪 `[[fd, revents], ...]`；超时空列表 |
| `epoll_create` | `()` | `int` epoll fd |
| `epoll_ctl` | `(epfd, op, fd, events=POLLIN)` | `bool`；`op` 用整数 `1/2/3`（`ADD/MOD/DEL`） |
| `epoll_wait` | `(epfd, maxev=64, timeout_ms=-1, eintr_retry=true)` | `list[list[int]]` 就绪 `[[fd, events], ...]`；超时空列表 |

### 管道与 FIFO

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `pipe` / `pipe2` | `(flags=0)` | `list[int]` `[读端fd, 写端fd]`，读端在前 |
| `pipe_nonblock` | `()` | `list[int]` `[rfd, wfd]`，两端均设 `O_NONBLOCK` |
| `mkfifo` | `(path, mode=0o600)` | `bool`（`mode` 如 `420` 即 `0o600`） |
| `fifo_open` | `(path, flags_or_mode=O_RDONLY, nonblock=false, timeout_ms=-1)` | `int` fd；`flags_or_mode` 可为 int 或 `"r"` / `"w"` / `"rw"`，`timeout_ms>0` 等待对端就绪 |
| `unlink` | `(path, ignore_missing=false)` | `bool` 删除文件/FIFO/套接字文件 |

### POSIX 消息队列 / SysV 消息队列

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `mq_open` | `(name, oflags=O_RDWR\|O_CREAT, mode=0o600, maxmsg=10, msgsize=8192)` | `int` `mqd_t`；`oflags` 也可传 `"rw"`/`"w"`/`"rc"` |
| `mq_send` | `(mqd, data, prio=0, timeout_ms=-1)` | `bool`；超时 `False` |
| `mq_receive` | `(mqd, maxsize=0, timeout_ms=-1)` | `list` `[data_bytes, priority]`；超时 `None`（`maxsize<=0` 取队列 `msgsize`） |
| `mq_close` / `mq_unlink` | `(mqd)` / `(name)` | `bool` 关闭句柄 / 按名删除 |
| `mq_getattr` | `(mqd)` | `dict`：`{flags, maxmsg, msgsize, curmsgs}` |
| `mq_notify` | `(mqd, signo)` | 队列非空时发信号 `signo` |
| `msgget` | `(key, flags=IPC_CREAT\|0o600)` | `int` SysV `msqid`；`key` 支持 int 或路径字符串（内部 ftok） |
| `ftok_key` | `(path, proj_id=1)` | `int` `key_t` |
| `msgsnd` | `(msqid, data, mtype=1, flags=0)` | `bool` |
| `msgrcv` | `(msqid, maxbytes=65536, mtype=0, flags=0)` | `list` `[mtype, data_bytes]`；`IPC_NOWAIT` 无消息返回 `None` |
| `msgctl` | `(msqid, cmd)` | `bool` 执行 `IPC_RMID` 等命令 |
| `msg_stat` | `(msqid)` | `dict`：`{msqid, byte_max, bytes, messages, ...}` |

### 共享内存

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `shm_create` | `(name, size, mode=0o600, excl=false)` | `int` 句柄（创建/打开并 mmap） |
| `shm_attach` | `(name, writable=true, req_size=0)` | `int` 句柄（`req_size=0` 取实际大小） |
| `shm_map_fd` | `(fd, size, writable=true, shared=true, offset=0)` | `int` 句柄（映射任意 fd，内部 dup） |
| `shm_open_fd` | `(name, flags=O_RDWR)` | `int` 原生 fd（配合 `shm_map_fd` 或 SCM_RIGHTS） |
| `shm_read` / `shm_write` | `(h, offset, n)` / `(h, offset, data)` | `bytes` / `int` 写入长度（严格边界检查） |
| `shm_read_i64` / `shm_write_i64` | `(h, offset)` / `(h, offset, value)` | `int` / 写入 8 字节整数（小端，适合无锁序号/环形队列） |
| `shm_memset` | `(h, offset, value, n)` | 填充字节（`value` 0–255） |
| `shm_size` / `shm_fd` | `(h)` | `int` 映射大小 / 底层 fd |
| `shm_sync` | `(h)` | `msync(MS_SYNC)` 刷盘 |
| `shm_close` | `(h)` | `munmap` 并关闭内部 fd（不删除系统 shm 对象） |
| `shm_unlink` | `(name)` | 按名删除 POSIX shm 对象 |
| `shmget` / `shmat` / `shmctl_rm` | `(key, size, flags=IPC_CREAT\|0o600)` / `(shmid, writable=true)` / `(shmid)` | `int` SysV id / `int` 统一 mmap 句柄 / 标记删除 |

### 信号量

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `sem_open` | `(name, oflags="rw", value=0, mode=0o600)` | `int` POSIX 命名信号量句柄；`oflags` 支持 `"rw"`/`"w"`/`"r"` 或 `O_CREAT` 位掩码 |
| `sem_wait` | `(h, timeout_ms=-1)` | `bool`（P 操作；超时 `False`） |
| `sem_post` | `(h, count=1)` | `bool`（V 操作 `count` 次） |
| `sem_value` | `(h)` | `int` 当前信号量值 |
| `sem_close` / `sem_unlink` | `(h)` / `(name)` | `bool` 关闭句柄 / 按名删除 |
| `semget` | `(key, nsems, flags=IPC_CREAT\|0o600)` | `int` SysV 信号量集 id |
| `semop` | `(semid, ops)` | 执行 `[[semnum, op, flag], ...]`（支持 `SEM_UNDO`） |
| `semctl_getval` / `semctl_setval` / `semctl_cmd` | `(semid, semnum)` / `(semid, semnum, val)` / `(semid, semnum, cmd)` | `int` 读取 / 设置 / 通用命令 |

> Android/bionic 平台上**不支持 System V 信号量**：以上 `semget` / `semop` / `semctl_*` 调用时抛 `OSError`；POSIX 命名信号量（`sem_open` ~ `sem_unlink`）在 bionic 上可用。

### 信号

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `kill` / `sigqueue` | `(pid, sig)` / `(pid, sig, value)` | 发送普通信号 / 带整型附加值的 `SIGQUEUE` |
| `sigprocmask` | `(how, sig_list)` | `list[int]` 旧掩码；`how` 为 `"block"`/`"unblock"`/`"setmask"` 或常量 |
| `sigpending` | `()` | `list[int]` 当前 pending 信号号 |
| `sigwait` | `(sig_list, timeout_ms=-1)` | `dict` `{sig, pid, uid, code, value}`；超时 `None` |
| `signal_set_handler` | `(sig)` | 安装异步信号安全计数 handler（只累加计数，不进入 VM） |
| `on_signal` | `(sig[, callback, timeout_ms=1000])` | 不传回调：安装计数 handler；传回调：循环消费已捕获信号并调 `cb(sig)`，返回处理次数 |
| `signal_dispatch` | `(callback, max_per_sig=16)` | `int` 在当前调用期间借用 `callback` 分发信号，返回回调次数 |
| `signal_pending` | `()` | `list[int]` 已捕获但未分发的信号号 |
| `signal_ignore` / `signal_default` | `(sig)` | 设置 `SIG_IGN` / `SIG_DFL`（不可忽略 `SIGKILL`/`SIGSTOP`） |
| `alarm` | `(seconds)` | `alarm()` 定时发送 `SIGALRM` |
| `signalfd_create` | `(sig_list)` | `int` Linux `signalfd`（内部屏蔽集合信号） |
| `signalfd_read` | `(fd, timeout_ms=-1)` | `list[int]` 就绪信号号；超时 `None` |

### Unix domain socket 与 SCM_RIGHTS

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `unix_socket` | `(type=SOCK_STREAM, nonblock=false)` | `int` AF_UNIX fd（支持 `@name` 抽象地址） |
| `unix_pair` | `(type=SOCK_STREAM, nonblock=false)` | `list[int]` `[fd1, fd2]` |
| `unix_bind` | `(fd, path)` | 绑定文件路径或 `@抽象名` |
| `unix_listen` | `(fd, backlog=128)` | 监听 |
| `unix_accept` | `(lfd, timeout_ms=-1)` | `int` 新连接 fd；超时 `None` |
| `unix_connect` | `(fd, path, timeout_ms=-1)` | 连接到对端（支持超时） |
| `send` / `recv` | `(fd, data[, flags])` / `(fd, n[, timeout_ms, flags])` | `int` 发送字节数 / `bytes` 接收数据 |
| `sendto_unix` / `recvfrom_unix` | `(fd, data, path)` / `(fd, n, timeout_ms=-1)` | `int` / `list` `[data_bytes, peer_addr_str]` |
| `unix_sockname` / `unix_peername` | `(fd)` | `str` 本端 / 对端地址 |
| `unix_send_fd` | `(sock, passfd, payload="F")` | 通过 `SCM_RIGHTS` 把 `passfd` 发给对端（伴随字节 payload） |
| `unix_recv_fd` | `(sock, timeout_ms=-1)` | `dict` `{fd: 收到的fd（未收到则 -1）, data: payload_bytes}` |

- 示例：[`example/native/01_fiso_pipe.x`](../../example/native/01_fiso_pipe.x)、[`02_fiso_fifo.x`](../../example/native/02_fiso_fifo.x)、[`03_fiso_shm_sem.x`](../../example/native/03_fiso_shm_sem.x)
- 实战：[`Practical/fiso-ipc/`](../../Practical/fiso-ipc/)

---

## `socket` — 网络全栈

130 个函数 + 60 个常量，涵盖底层 socket/TCP/UDP/poll/epoll、统一明文/TLS Stream、HTTP/HTTPS、WebSocket（ws/wss）、SSE、FTP/FTPS、网络接口与定位。

### 底层 socket 与 I/O

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `version` | `()` | `str` `"0.1.0"` |
| `socket_create` / `create` | `(domain, type, protocol=0)` | `int` fd |
| `bind` / `listen` / `connect` | `(fd, host, port)` / `(fd, backlog=128)` / `(fd, host, port[, timeout_ms])` | 成功 / `int` fd |
| `accept` / `accept_fd` | `(lfd, timeout_ms=-1)` | `list` `[conn_fd, addr_dict]` / `int` conn_fd；超时 `None` |
| `send` / `send_all` / `tcp_send` | `(fd, data[, flags])` | `int` 发送字节数 |
| `recv` / `tcp_recv` | `(fd, n, timeout_ms=-1)` | `bytes`；超时/EOF `None` |
| `recv_exact` | `(fd, n, timeout_ms=-1)` | `bytes` 读满 `n` 字节 |
| `recv_line` / `tcp_recv_line` | `(fd, max_size, timeout_ms=-1)` | `str`（不含 `\n`）；超时/EOF `None` |
| `sendto` / `recvfrom` | `(fd, data, host, port)` / `(fd, n, timeout_ms=-1)` | `int` / `list` `[data_bytes, addr_dict]` |
| `udp_socket` | `()` | `int` UDP fd |
| `udp_multicast_join` / `udp_multicast_leave` | `(fd, group[, iface])` | 加入/退出组播 |
| `shutdown` / `close` | `(fd, how=SHUT_RDWR)` / `(fd)` | 关闭 |
| `socket_pair` | `(domain, type)` | `list[int]` `[a_fd, b_fd]` |
| `setsockopt` / `getsockopt` | `(fd, level, optname, value)` / `(fd, level, optname)` | `bool` / 选项值 |
| `getsockname` / `getpeername` | `(fd)` | `dict` `{family, host, port, path}`（AF_UNIX 时 `path` 有效） |
| `set_nonblock` / `fcntl` | `(fd, enable=true)` / `(fd, cmd, arg=0)` | `bool` / `int` |
| `poll` | `(fds, timeout_ms=-1)` | `list[list[int]]` 就绪 `[[fd, revents], ...]`；超时空列表 |
| `epoll_create` | `()` | `int` epfd |
| `epoll_ctl` | `(epfd, op, fd, events=EPOLLIN)` | `bool`；`op` 支持 int 或 `"add"`/`"mod"`/`"del"` |
| `epoll_wait` | `(epfd, maxev=64, timeout_ms=-1)` | `list[list[int]]` 就绪 `[[fd, events], ...]` |
| `inet_pton` / `inet_ntop` | `(family, addr)` / `(family, bytes)` | `bytes` / `str` |
| `resolve` | `(host)` | `list[dict]`，每项 `{host, port, family, socktype, protocol}` |

### TCP 服务循环

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `tcp_server` | `(host, port, backlog=128, reuseaddr=true)` | `int` 监听 fd（`port=0` 由系统分配，用 `getsockname` 取回） |
| `tcp_connect` | `(host, port, timeout_ms=10000[, af, connect_timeout])` | `int` 已连接 fd |
| `tcp_serve` | `(lfd, callback, max_conn=-1, timeout_ms=-1, close_each=true)` | `int` **本次处理的连接数**；`callback(fd, peer_dict)` 返回 `False` 提前终止，`peer_dict` 含 `{fd, host, port}` |
| `tcp_accept` | `(lfd, timeout_ms=-1)` | 同 `accept` |

### Stream / TLS

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `stream_wrap` | `(fd, own_fd=true)` | `int` stream 句柄 |
| `tls_ctx_new` / `tls_ctx_close` | `([verify])` / `(ctx)` | `int` ctx 句柄 / 关闭 |
| `tls_stream_from_fd` | `(ctx_h, fd, server=false, sni="", timeout_ms=10000, own_fd=true)` | `int` TLS stream 句柄 |
| `tls_stream_wrap` | `(stream_h, servername="", timeout_ms=10000, verify=true, ca_file="")` | 明文 stream 升级为 TLS 客户端流 |
| `tcp_connect_stream` | `(host, port, timeout_ms=10000, tls=false, servername="", ca_file="", verify=true, alpn="")` | `int` stream 句柄 |
| `stream_read` / `stream_read_exact` / `stream_read_line` | `(h, n[, timeout_ms])` | `bytes` / `str`；超时 `None`（`b""` 表示 EOF） |
| `stream_write` | `(h, data[, timeout_ms])` | `int` 写入字节数 |
| `stream_fd` / `stream_is_tls` / `stream_tls_info` | `(h)` | `int` fd / `bool` / `dict` TLS 信息 |
| `stream_shutdown` / `stream_close` / `stream_detach_fd` | `(h)` | 关闭 / `int` 取出底层 fd |

### HTTP 客户端与报文工具

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `http_request` | `(method, url, headers=None, body="", timeout_ms=10000, max_redir=5, verify_tls=true, ca_file="")` | `dict`：`{status:int, reason:str, headers:dict, body:bytes, ok:bool, url:str}`；自动处理 TLS/重定向/超时，失败抛 `OSError` |
| `http_parse_request` | `(stream_h, timeout_ms=10000)` | `dict`：`{method:str, path:str, version:str, headers:dict, body:bytes}`（首参是 stream 句柄） |
| `http_response` | `(status=200, headers=None, body="", reason="")` | `bytes` 完整 HTTP/1.1 响应报文（自动补 `Content-Length` / `Content-Type` / `Connection`） |

### 网络信息与定位

| 函数 | 返回值 |
| --- | --- |
| `gethostname` / `getfqdn` / `local_ip` / `public_ip` | `str` |
| `interfaces` / `default_gateway` / `arp_table` | `list[dict]` / `str` / `list[dict]`（网卡含 `name`/`index`/`mac`/`ipv4`/`ipv6` 等） |
| `dns_lookup` / `dns_reverse` / `tcp_ping` / `ip_geolocate` | `list[dict]` / `list[str]` / `bool`(或延迟) / `dict` |

### WebSocket（ws:// 与 wss://）

| 函数 | 返回值 |
| --- | --- |
| `ws_connect` / `ws_accept` / `ws_accept_fd` | `int` ws 句柄 |
| `ws_send` / `ws_send_text` / `ws_send_binary` / `ws_ping` / `ws_pong` | `bool` |
| `ws_recv` | `dict` 事件：`{type:"text"/"binary"/"ping"/"pong"/"close", text/data/code/reason}`；超时 `None` |
| `ws_close` / `ws_disconnect` / `ws_is_open` / `ws_state` | `bool` / `bool` / `bool` / `int`（`WS_STATE_OPEN/CLOSING/CLOSED`） |
| `ws_close_code` / `ws_subprotocol` / `ws_request_info` / `ws_stats` | `int` / `str` / `dict` / `dict`（`{msgs_in, msgs_out, ...}`） |
| `ws_frame_text` / `ws_frame_ctrl` / `ws_frame_len` / `ws_accept_key` / `ws_handshake_check` / `ws_close_code_valid` | `bytes` / `bytes` / `int` / `str` / `dict` `{ok, rc, accept}` / `bool` |

### SSE 与 FTP/FTPS

| 函数 | 返回值 |
| --- | --- |
| `sse_format` / `sse_parse` | `str` / `dict` `{event, data, id, retry}` |
| `sse_server_headers` / `sse_send` | `bool`（SSE 响应头 / 发送事件） |
| `sse_client_connect` / `sse_client_next` / `sse_client_close` | `int` 句柄 / `dict`（含 `event`/`data`/`eof`，超时 `None`）/ `bool` |
| `ftp_connect` | `int` FTP 句柄（支持 `ftps://`） |
| `ftp_command` / `ftp_last_reply` / `ftp_last_code` | `str` 响应 / `str` / `int` |
| `ftp_pwd` / `ftp_size` / `ftp_mdtm` / `ftp_nlst` / `ftp_list` | `str` / `int` / `str`(14 位时间) / `list[str]` / `list[str]` |
| `ftp_retr_bytes` / `ftp_download` / `ftp_stor_bytes` / `ftp_stor_file` / `ftp_upload` | `bytes` / `int` 写入字节数 / `int` 上传字节数 |
| `ftp_cwd` / `ftp_cdup` / `ftp_mkdir` / `ftp_rmdir` / `ftp_rename` / `ftp_delete` / `ftp_noop` / `ftp_type` / `ftp_pasv` / `ftp_port` / `ftp_pasv_mode` / `ftp_quit` / `ftp_close` | `bool`（部分命令返回 `str` 状态） |

- 示例：[`example/native/04_socket_pair.x`](../../example/native/04_socket_pair.x)、[`05_socket_tcp.x`](../../example/native/05_socket_tcp.x)、[`06_socket_http.x`](../../example/native/06_socket_http.x)
- 实战：[`Practical/socket-server/`](../../Practical/socket-server/)

---

## `openssl` — OpenSSL 3

59 个函数 + 9 个常量。`version()` 返回的是底层 OpenSSL 库版本串（如 `"OpenSSL 3.0.13 30 Jan 2024"`），不是包版本。

### 摘要、编码与随机

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `version` / `get_const` | `()` / `(name)` | `str` OpenSSL 版本 / `int` 常量值 |
| `rand_bytes` | `(n)` | `bytes` `n` 个密码学随机字节 |
| `base64_encode` / `base64_decode` | `(data)` | `str` / `bytes` |
| `hex_encode` / `hex_decode` | `(data)` | `str` / `bytes` |
| `hash` / `hash_bytes` | `(data, alg="sha256")` | `str` 小写十六进制摘要 / `bytes` 原始摘要（支持 `md5`/`sha1`/`sha256`/`sha512`） |
| `hash_new` / `hash_update` / `hash_final` / `hash_close` | `(alg)` / `(h, data)` / `(h)` / `(h)` | `int` 句柄 / `bool` / `str` 十六进制摘要 / 关闭 |
| `hmac` / `hmac_bytes` | `(data, key, alg="sha256")` | `str` 十六进制 HMAC / `bytes` 原始 HMAC |
| `hkdf` | `(ikm, salt, info, len, alg="sha256")` | `bytes` 长度 `len` 的派生密钥 |
| `pbkdf2` | `(pw, salt, iter, len, alg="sha256")` | `bytes` 长度 `len` 的派生密钥 |

### 对称与 AEAD 加密

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `cipher_encrypt` / `cipher_decrypt` | `(alg, key, iv, data, pad=true)` | `bytes` 密文 / 明文（解密认证/padding 失败抛 `OSError`） |
| `aes_gcm_encrypt` / `aes_gcm_decrypt` | `(key, nonce, data, aad="")` | `bytes` 密文（含 16B GCM tag）/ 明文；`key` 32B、`nonce` 12B |
| `aead_encrypt` / `aead_decrypt` | `(alg, key, nonce, data, aad="")` | `bytes`；通用 AEAD（如 `"aes-256-gcm"`），认证失败抛 `OSError` |

### 密钥、签名与非对称加密

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `key_generate` | `(type="rsa", bits=2048, curve="prime256v1", pass="")` | `dict` `{private_pem, public_pem, type}`；`type` 支持 `"rsa"`/`"ec"`/`"ed25519"` |
| `key_sign` | `(priv_pem, data, alg="sha256", pss=false)` | `bytes` 签名 |
| `key_verify` | `(pub_pem, data, sig[, alg, pss])` | `bool` 验签通过为 `True`，否则 `False` |
| `rsa_encrypt` / `rsa_decrypt` | `(pem, data, pad="pkcs1")` | `bytes`；`pad` 支持 `"pkcs1"`/`"oaep"` |
| `ecdh_derive` | `(priv_pem, pub_pem)` | `bytes` ECDH 共享密钥 |

### 证书与 TLS 上下文

| 函数 | 参数签名 | 返回值 |
| --- | --- | --- |
| `cert_self_signed` | `(cn, days)` | `dict` `{cert_pem, key_pem}` |
| `cert_sign_by_ca` | `(cn, sans, ca_cert_pem, ca_key_pem, days=365, is_ca=false)` | `dict` `{cert_pem, key_pem}` |
| `x509_info` | `(cert_pem)` | `dict` `{subject, issuer, cn, not_before, not_after, ...}`；解析失败抛 `OSError` |
| `x509_verify` | `(cert_pem, ca_pem, hostname="")` | `dict` `{ok, code, error}` |
| `ctx_new` / `ctx_close` | `(...)` / `(ctx)` | `int` SSL_CTX 句柄 / 关闭 |
| `ctx_load_cert` / `ctx_load_ca` | `(ctx, cert_or_file, key_or_file, password="")` / `(ctx, ca_pem_or_file, capath="")` | 加载证书 / CA |
| `ctx_set_verify` / `ctx_set_cipher_list` / `ctx_set_ciphersuites` / `ctx_set_alpn` | `(ctx, ...)` | 配置上下文 |
| `ssl_new` / `ssl_mem_new` / `ssl_close` | `(ctx, fd, server=false, servername="", alpn="")` / `(ctx, server=false, servername="")` / `(ssl)` | `int` SSL 句柄 / 关闭 |
| `ssl_bio_in` / `ssl_bio_out` | `(ssl, data)` / `(ssl)` | 内存 BIO 喂入数据 / 取出待发 `bytes` |
| `ssl_handshake` | `(ssl, timeout_ms=30000)` | `bool`（内存 BIO 模式 `WANT_READ` 返回 `False`，喂数据后重调） |
| `ssl_read` / `ssl_write` | `(ssl, max_bytes[, timeout_ms])` / `(ssl, data[, timeout_ms])` | `bytes` / `int`；超时或需更多数据返回 `None`，`b""` 表示 close_notify/EOF |
| `ssl_shutdown` / `ssl_pending` / `ssl_is_init_finished` | `(ssl)` | 关闭 / `int` 待读字节 / `bool` |
| `ssl_version` / `ssl_cipher` / `ssl_cipher_bits` / `ssl_alpn` / `ssl_verify_result` / `ssl_peer_cert` / `ssl_peer_cert_chain` | `(ssl)` | `str` / `str` / `int` / `str` / `int` / `str` PEM / `list[str]` PEM 链 |

- 示例：[`example/native/07_openssl_crypto.x`](../../example/native/07_openssl_crypto.x)、[`08_openssl_x509.x`](../../example/native/08_openssl_x509.x)
