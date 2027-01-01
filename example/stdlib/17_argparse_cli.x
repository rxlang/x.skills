# 17 argparse：声明式命令行参数解析
import argparse

p = argparse.ArgumentParser("demo")
p.add_argument("--port", type=int, default=8080, help="监听端口")
p.add_argument("--verbose", action="store_true", help="输出详细日志")
p.add_argument("--mode", choices="fast,safe", default="fast")
p.add_argument("host")

args = p.parse_args(["--port", "9000", "--verbose", "--mode", "safe", "example.com"])
assert args.port == 9000
assert args.verbose == True
assert args.mode == "safe"
assert args.host == "example.com"

# --name=value 形式；未加 --verbose 时为默认 False
args2 = p.parse_args(["--port=8100", "localhost"])
assert args2.port == 8100
assert args2.verbose == False
assert args2.mode == "fast"
assert args2.host == "localhost"

print("17_argparse_cli OK")
