# 20 模块与导入：相对 import、命名空间、__name__ / __file__
import math
import os
from os import path

assert math.sqrt(16) == 4.0
assert path.join("a", "b") == "a/b"
assert __name__ == "__main__"
assert __file__.endswith("20_modules_imports.x")
print("20_modules_imports OK")
