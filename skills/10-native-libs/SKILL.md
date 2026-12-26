# 10 非标准库：仅 fiso / openssl / socket

> 本仓库覆盖的非标准库**仅** `@rxlang/fiso`、`@rxlang/openssl`、`@rxlang/socket` 三个原生包（均支持六平台，含 bionic）。安装：`xen add @rxlang/<name>`。

## `@rxlang/fiso` — 文件与 IPC 原语
`pipe` `pipe2` `pipe_nonblock` `read` `read_exact` `write` `write_all` `set_nonblock` `flock` `fstat` `ftruncate` `lseek` `fionread` `mkfifo` `fifo_open` `poll` `epoll_*` `shm_*` `sem_*` `msg*` `mq_*` `getpid` `kill` 等。
- Android/bionic 无 POSIX mqueue / `shm_open`：相关函数在 bionic 上保留导出面但抛 `OSError`，不要依赖。
- 示例：[`example/native/01_fiso_pipe.x`](../example/native/01_fiso_pipe.x)、[`02_fiso_fifo.x`](../example/native/02_fiso_fifo.x)、[`03_fiso_shm_sem.x`](../example/native/03_fiso_shm_sem.x)
- 实战：[`Practical/fiso-ipc/`](../Practical/fiso-ipc/)

## `@rxlang/socket` — 网络全栈
`socket_pair` `tcp_server` `tcp_connect` `tcp_serve` `send_all` `recv` `recv_line` `udp_socket` `sendto` `recvfrom` `poll` `epoll_*` `http_request` `http_parse_request` `resolve` `tls_*` `stream_*` WebSocket/SSE/FTP 等。
- `recv_line` 等待 `
` 或超时，务必给 `timeoutMs`；发送行协议要带 `
`。
- `tcp_serve(lfd, callback, max_conn, timeout_ms, close_each)`：callback 返回 `false` 可提前终止。
- 示例：[`example/native/04_socket_pair.x`](../example/native/04_socket_pair.x)、[`05_socket_tcp.x`](../example/native/05_socket_tcp.x)、[`06_socket_http.x`](../example/native/06_socket_http.x)
- 实战：[`Practical/socket-server/`](../Practical/socket-server/)

## `@rxlang/openssl` — OpenSSL 3
`hash(data, alg="sha256")` `hmac(data, key, alg)` `hkdf(ikm,salt,info,len,alg)` `pbkdf2(pw,salt,iter,len,alg)` `aes_gcm_encrypt(key,nonce,data,aad)` / `decrypt` `rand_bytes` `base64_*` `hex_*` `key_generate(type,bits)`（返回含 `private_pem`/`public_pem` 的字典） `key_sign(priv_pem,data)` `key_verify(pub_pem,data,sig)` `cert_self_signed(cn,days)` `x509_info(cert_pem)` 以及完整 TLS `ctx_*`/`ssl_*`。
- 示例：[`example/native/07_openssl_crypto.x`](../example/native/07_openssl_crypto.x)、[`08_openssl_x509.x`](../example/native/08_openssl_x509.x)
