# socket-server/client.x — 用 socket.http_request 测试本地服务器
# 先启动 server.x，再运行：xen run Practical/socket-server/client.x [port]
import socket
import sys

PORT = int(sys.argv[1]) if len(sys.argv) > 1 and sys.argv[1].isdigit() else 18765
base = "http://127.0.0.1:" + str(PORT)

r1 = socket.http_request("GET", base + "/health")
assert r1["status"] == 200 and r1["ok"]
print("/health ->", r1["body"].decode())

r2 = socket.http_request("POST", base + "/echo", {}, "hello from x-lang")
assert r2["status"] == 200 and "hello from x-lang" in r2["body"].decode()
print("/echo ->", r2["body"].decode().replace("\\n", " | "))

r3 = socket.http_request("GET", base + "/nope")
assert r3["status"] == 404
print("/nope ->", r3["status"], r3["reason"])
