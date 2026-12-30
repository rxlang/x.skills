# 自定义下载器 d.x 模板：可直接复制为 .x/d/d.x（或 $X_HOME/d/d.x）
# 触发方式：修改 d.x 使哈希变化 → 下次 xen add / xen update 询问 y/n →
#           同意后同哈希不再询问；失败时自动回退 wget / curl / 内置下载器。
# 本例只用内置标准库（socket.http_request + hashlib），无需 wget/curl 等外部命令。
import os
import sys
import socket
import hashlib

def env_or(key, default):
    v = os.getenv(key)
    return v if v else default

def try_download(out, urls, expected_sha):
    """按候选 URL 顺序尝试 GET；给出 expected_sha 时校验 sha256；成功返回命中 URL。"""
    headers = {"User-Agent": "xen-custom-dl/1.0"}
    for url in urls:
        try:
            r = socket.http_request("GET", url, headers, "", 30000)
            if not r["ok"]:
                continue
            body = r["body"]
            if expected_sha:
                if hashlib.sha256(body).hexdigest().lower() != expected_sha.lower():
                    continue
            with open(out, "wb") as f:
                f.write(body)
            return url
        except Exception:
            continue
    return None

def run_as_custom_dl():
    # xen 调用约定：xen run <d.x> <输出路径> <url1> [url2 ...]
    # 同时注入 XEN_DL_OUT / XEN_DL_URLS / XEN_DL_SHA256 / XEN_DL_MIRRORS
    out = env_or("XEN_DL_OUT", sys.argv[1])
    urls = sys.argv[2:]
    if not urls:
        urls = [u for u in env_or("XEN_DL_URLS", "").split(" ") if u]
    sha = env_or("XEN_DL_SHA256", "")
    hit = try_download(out, urls, sha)
    if hit == None:
        print("下载失败：所有候选 URL 均未通过", file=sys.stderr)
        return 1
    print("自定义下载完成:", hit)
    return 0

def demo():
    """无参数直接 xen run 时，起一个本地 HTTP 服务演示整条下载+校验流程。"""
    payload = "hello custom downloader\n"
    sha = hashlib.sha256(payload).hexdigest()
    lfd = socket.tcp_server("127.0.0.1", 0)
    port = socket.getsockname(lfd)["port"]

    def srv():
        def handle(fd, peer):
            req = ""
            while not req.endswith("\r\n\r\n"):
                chunk = socket.recv(fd, 4096, 2000)
                if chunk == None or len(chunk) == 0:
                    break
                req += chunk.decode()
            resp = "HTTP/1.1 200 OK\r\nContent-Length: " + str(len(payload)) + "\r\n\r\n" + payload
            socket.send_all(fd, resp)
            socket.close(fd)
            return True
        socket.tcp_serve(lfd, handle, -1, 2000, True)

    go srv()
    url = f"http://127.0.0.1:{port}/pkg.xe"
    out = "/tmp/xskills_custom_dl_demo.bin"
    assert try_download(out, [url], sha) == url
    with open(out, "rb") as f:
        assert f.read().decode() == payload  # 二进制读返回 bytearray，可直接 decode()
    assert try_download(out, [url], "0" * 64) == None  # sha256 不匹配时拒绝
    print("14_custom_downloader OK")

if __name__ == "__main__":
    out = os.getenv("XEN_DL_OUT")
    if (out != None and out != "") or len(sys.argv) >= 3:
        sys.exit(run_as_custom_dl())
    demo()
