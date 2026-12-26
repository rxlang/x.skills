# socket-server/server.x — 用 @rxlang/socket 写多路由 HTTP 服务器
# 运行：xen add @rxlang/socket && xen run Practical/socket-server/server.x [port]
# 默认监听 127.0.0.1:18765；Ctrl-C 或收到 /shutdown 退出。
import socket
import sys
import os
import json
import urllib.parse

PORT = int(sys.argv[1]) if len(sys.argv) > 1 and sys.argv[1].isdigit() else 18765
lfd = socket.tcp_server("127.0.0.1", PORT)
print("HTTP server listening on http://127.0.0.1:" + str(PORT))

routes = {
    "/": "text/plain",
    "/health": "application/json",
    "/echo": "text/plain",
    "/shutdown": "text/plain",
}

def http_resp(status, body, ctype="text/plain"):
    reason = "OK" if status == 200 else ("Not Found" if status == 404 else "Method Not Allowed")
    hdr = "HTTP/1.1 " + str(status) + " " + reason + "\r\n" + \
          "Content-Type: " + ctype + "\r\n" + \
          "Content-Length: " + str(len(body)) + "\r\n" + \
          "Connection: close\r\n\r\n"
    return hdr + body

def dispatch(method, path, query, headers, body):
    if path == "/health":
        return http_resp(200, json.dumps({"ok": True, "pid": os.getpid(), "routes": sorted(list(routes.keys()))}),
                         "application/json")
    if path == "/echo":
        return http_resp(200, "METHOD=" + method + "\nBODY=" + body)
    if path == "/shutdown":
        return http_resp(200, "bye\n")
    if path == "/" or path.startswith("/static/"):
        return http_resp(200, "x.skills socket-server: " + path + "\n")
    return http_resp(404, "404 not found: " + path + "\n")

def handle(fd, peer):
    # 读请求头（最多 16KB），再按 Content-Length 读请求体
    raw = ""
    while "\r\n\r\n" not in raw:
        chunk = socket.recv(fd, 4096, 3000)
        if chunk == None or len(chunk) == 0: return True
        raw += chunk.decode()
        if len(raw) > 16384: break
    head, _, rest = raw.partition("\r\n\r\n")
    lines = head.split("\r\n")
    parts = lines[0].split(" ")
    method = parts[0] if len(parts) > 0 else "GET"
    target = parts[1] if len(parts) > 1 else "/"
    path, _, query = target.partition("?")
    headers = {}
    for l in lines[1:]:
        k, sep, v = l.partition(":")
        if sep != "": headers[k.strip().lower()] = v.strip()
    n = int(headers.get("content-length", "0"))
    body = rest
    while len(body) < n:
        chunk = socket.recv(fd, 4096, 3000)
        if chunk == None or len(chunk) == 0: break
        body += chunk.decode()
    resp = dispatch(method, path, query, headers, body[:n])
    socket.send_all(fd, resp, 3000)
    return path != "/shutdown"

socket.tcp_serve(lfd, handle, -1, 60000, True)
socket.close(lfd)
print("server stopped")
