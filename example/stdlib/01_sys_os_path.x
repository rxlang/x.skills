# 标准库：sys / os / os.path / pathlib / shutil
import sys
import os
import shutil
from pathlib import Path

assert len(sys.argv) >= 1 and sys.version != ""
assert sys.platform in ["linux", "macos", "windows", "unknown"]
cwd = os.getcwd()
assert os.path.isabs(cwd)
assert os.path.join("a", "b", "c") == "a/b/c"
assert os.path.basename("/tmp/a.txt") == "a.txt"
assert os.path.dirname("/tmp/a.txt") == "/tmp"
assert os.path.splitext("a.tar.gz") == ["a.tar", ".gz"]
assert os.path.normpath("/tmp/sub/../a") == "/tmp/a"

d = "/tmp/x_skills_stdlib01"
if os.path.exists(d): shutil.rmtree(d)
os.makedirs(d + "/nested")
p = Path(d + "/nested/f.txt")
p.write_text("hello")
assert p.exists() and p.read_text() == "hello"
assert list(os.listdir(d)) == ["nested"]
shutil.copyfile(p.path if hasattr(p, "path") else d + "/nested/f.txt", d + "/copy.txt")
assert Path(d + "/copy.txt").read_text() == "hello"
shutil.rmtree(d)
print("01_sys_os_path OK")
