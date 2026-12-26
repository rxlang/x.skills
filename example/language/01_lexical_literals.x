# 01 词法与字面量：注释、缩进、数字、字符串、容器
# 单行注释；多行字面量用三引号

a = 42
b = 1_000_000          # 下划线分隔
c = 0xFF               # 十六进制
d = 0b1010             # 二进制
e = 0o77               # 八进制
f = 3.14e-2
assert a + b == 1000042 and c == 255 and d == 10 and e == 63

s1 = "双引号"
s2 = '单引号'
s3 = """三引号
多行字符串"""
s_raw = r"\d+\.\d+"      # 原始串不转义
name = "世界"
s_fmt = f"你好, {name}! {a + 1}"
s_rfmt = rf"\d+={a}"
assert "多行" in s3 and s_raw == "\\d+\\.\\d+"
assert s_fmt == "你好, 世界! 43" and s_rfmt == "\\d+=42"
assert len("你好世界") == 4 and "你好世界"[1:3] == "好世"

lst = [1, 2, 3]
tup = (1, "a", True)
dct = {"k": 1, "nested": [2, 3]}
st = {1, 2, 3}
assert lst[1] == 2 and tup[2] == True and dct["k"] == 1 and 3 in st
print("01_lexical_literals OK")
