# 20 模块与导入：相对 import、命名空间、__name__ / __file__
import math
import os
from os import path

assert math.sqrt(16) == 4.0
assert path.join("a", "b") == "a/b"

# Swift 风格选择性 import：import [import-kind] 模块名.符号名（只绑定符号，校验种类）
import func math.sqrt as sqrt2
import func os.path.join as join2
import var math.pi as PI
assert sqrt2(9) == 3.0 and join2("p", "q") == "p/q" and abs(PI - 3.141592653589793) < 1e-12
import struct
assert struct.calcsize(">I") == 4          # 未跟 模块名.符号名 → 导入名为 struct 的包
import math as m2
assert m2.sqrt(4) == 2.0                   # 普通模块导入不受影响
assert __name__ == "__main__"
assert __file__.endswith("20_modules_imports.x")
print("20_modules_imports OK")
