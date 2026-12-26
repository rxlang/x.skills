# 非标准库 @rxlang/socket：内置 HTTP 客户端（含 TLS/重定向/超时）
import socket

# 对本地 TCP 服务发一个原始 HTTP/1.1 请求，再用 http_parse_request 解析
lfd = socket.tcp_server("127.0.0.1", 0)
port = socket.getsockname(lfd)["port"]
raw = [""]

def srv():
    def handle(fd, peer):
        req = ""
        while not req.endswith("\r\n\r\n"):
            chunk = socket.recv(fd, 4096, 2000)
            if chunk == None or len(chunk) == 0: break
            req += chunk.decode()
        raw[0] = req
        socket.send_all(fd, "HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nok")
        return True
    socket.tcp_serve(lfd, handle, 1, 2000, True)

go srv()
resp = socket.http_request("GET", f"http://127.0.0.1:{port}/ping", {}, "", 2000)
assert resp["status"] == 200 and resp["body"].decode() == "ok"
assert "GET /ping" in raw[0]
print("06_socket_http OK")
