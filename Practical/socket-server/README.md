# socket-server — 用 @rxlang/socket 写 HTTP 服务器

纯 x-lang 实现的单进程 HTTP/1.1 服务器，覆盖：监听/端口复用、请求头与 Content-Length 解析、路由分派、JSON 响应、优雅退出；客户端示例覆盖 GET/POST/404。

```sh
xen add @rxlang/socket
xen run Practical/socket-server/server.x 18765     # 终端 A
xen run Practical/socket-server/client.x 18765     # 终端 B
```

也可以直接用 `curl http://127.0.0.1:18765/health`。访问 `/shutdown` 后服务退出。

关键 API：`tcp_server` / `tcp_serve` / `recv` / `send_all` / `http_request` / `getsockname`。
相关示例：[`example/native/05_socket_tcp.x`](../../example/native/05_socket_tcp.x)、[`06_socket_http.x`](../../example/native/06_socket_http.x)。
