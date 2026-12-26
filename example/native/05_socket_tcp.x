# 非标准库 @rxlang/socket：TCP 回显服务器 + 客户端（一次性进程内演示）
import socket

lfd = socket.tcp_server("127.0.0.1", 0)
port = socket.getsockname(lfd)["port"]
server_done = [None]

def server():
    def handle(fd, peer):
        line = socket.recv_line(fd, 4096, 3000)
        if line == None: return True
        socket.send_all(fd, "ECHO:" + line.strip() + "\n")
        return True
    server_done[0] = socket.tcp_serve(lfd, handle, 1, 3000, True)

go server()
cfd = socket.tcp_connect("127.0.0.1", port, 3000)
try:
    socket.send_all(cfd, "hello tcp\n")
    assert socket.recv_line(cfd, 4096, 3000).strip() == "ECHO:hello tcp"
finally:
    socket.close(cfd)
print("05_socket_tcp OK")
