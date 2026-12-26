# 17 文件与目录 I/O：open/with、os.path、os.walk、Path
import os
import pathlib
import shutil

root = "/tmp/x_skills_io_demo"
if os.path.exists(root):
    shutil.rmtree(root)
os.makedirs(root + "/sub")

with open(root + "/a.txt", "w") as f:
    f.write("你好\nline2\n")
with open(root + "/sub/b.txt", "w") as f:
    f.write("B")

assert os.path.exists(root + "/a.txt")
assert os.path.getsize(root + "/a.txt") > 0
assert os.path.basename(root + "/a.txt") == "a.txt"
assert os.path.splitext("a.txt") == ["a", ".txt"]
assert os.path.normpath(root + "/sub/../a.txt") == root + "/a.txt"
assert os.path.dirname(root + "/a.txt") == root

found = []
for d, dirs, files in os.walk(root):
    for fn in files:
        found.append(os.path.join(d, fn))
assert len(found) == 2

p = pathlib.Path(root + "/a.txt")
assert p.exists() and p.read_text().startswith("你好")
shutil.rmtree(root)
print("17_file_io OK")
