# 03 另起一个进程：读回上一次进程自动落盘的状态
import json
import class app.*

try:
    data = json.loads(open("_autosave.json", "r").read())
except OSError:
    data = {"tasks": ["写示例"]}
    open("_autosave.json", "w").write(json.dumps(data))
tasks = ref(data["tasks"])
print("新进程恢复:", tasks.value)
