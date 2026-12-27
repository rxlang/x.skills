# cases/11_http_json_api.x — 用 @rxlang/socket 写 JSON REST API（自包含服务+客户端）
# 安装：xen add @rxlang/socket
import socket
import json

lfd = socket.tcp_server("127.0.0.1", 0)
port = socket.getsockname(lfd)["port"]

def handle(fd, peer):
    req = ""
    while "\r\n\r\n" not in req:
        chunk = socket.recv(fd, 4096, 2000)
        if chunk == None or len(chunk) == 0: break
        req += chunk.decode()
    if req == "": return True
    line = req.splitlines()[0]
    path = line.split(" ")[1]
    if path == "/health":
        body = json.dumps({"status": "ok"})
        code = 200
    elif path == "/echo":
        body = json.dumps({"echo": "hello"})
        code = 200
    else:
        body = json.dumps({"error": "not found"})
        code = 404
    resp = socket.http_response(code, {"Content-Type": "application/json"}, body)
    socket.send_all(fd, resp)
    return True

go socket.tcp_serve(lfd, handle, 3, 2000, True)
r1 = socket.http_request("GET", f"http://127.0.0.1:{port}/health", {}, "", 2000)
assert r1["status"] == 200 and json.loads(r1["body"].decode())["status"] == "ok"
r2 = socket.http_request("GET", f"http://127.0.0.1:{port}/missing", {}, "", 2000)
assert r2["status"] == 404
socket.close(lfd)
print("11_http_json_api OK")
