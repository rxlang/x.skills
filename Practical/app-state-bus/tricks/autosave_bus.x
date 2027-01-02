# 03 没有 save 按钮的持久化：状态一变，watch 回调同步把快照落盘
import class app.*
import json

path = "_autosave.json"
tasks = ref(["写示例"])

def save(nv, ov):
    open(path, "w").write(json.dumps({"tasks": nv}))
    print("  [autosave]", len(nv), "项 ->", path)

stop = watch(tasks, save)

def add(x):
    tasks.value = tasks.value + [x]
