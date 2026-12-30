# 内置原生库 socket：socketpair（同机双工字节流，零端口）
import socket

a, b = socket.socket_pair(socket.AF_UNIX, socket.SOCK_STREAM)
try:
    socket.send_all(a, "ping from A\n")
    assert socket.recv_line(b, 4096, 3000).strip() == "ping from A"
    socket.send_all(b, "pong from B\n")
    assert socket.recv_line(a, 4096, 3000).strip() == "pong from B"
finally:
    socket.close(a); socket.close(b)
print("04_socket_pair OK")
