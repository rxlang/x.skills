# 标准库：json / csv / struct / string / textwrap
import json
import csv
import struct
import string
import textwrap

obj = {"name": "x.skills", "n": 3, "tags": ["ai", "docs"]}
s = json.dumps(obj)
assert json.loads(s) == obj
assert json.dumps(obj, indent=2).find("\n") >= 0

# csv：字符串编解码
text = csv.write([["a", "b"], ["1", "2"]])
rows = csv.read(text)
assert rows == [["a", "b"], ["1", "2"]]

# struct：二进制打包/解包
packed = struct.pack("<II", 7, 42)
assert struct.unpack("<II", packed) == [7, 42] or list(struct.unpack("<II", packed)) == [7, 42]
assert string.ascii_lowercase.startswith("abcdef")
assert textwrap.dedent("    hello\n    world") == "hello\nworld"
print("03_json_csv_struct OK")
