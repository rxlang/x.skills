# cases/10_cli_todo.x — 命令行待办（sys.argv + json 文件持久化 + match/case）
import sys
import json
import os

STORE = "/tmp/x_skills_todo.json"

def load():
    if os.path.isfile(STORE):
        return json.loads(open(STORE).read())
    return []

def save(items):
    open(STORE, "w").write(json.dumps(items))

def main(args):
    cmd = args[1] if len(args) > 1 else "list"
    items = load()
    match cmd:
        case "add":
            items.append(args[2])
            save(items)
            return "added: " + args[2]
        case "list":
            return str(len(items)) + " items: " + ", ".join(items)
        case "clear":
            save([])
            return "cleared"
        case _:
            return "usage: add <text> | list | clear"

if __name__ == "__main__":
    save([])                     # 自测前清空
    assert main(["todo", "add", "write docs"]) == "added: write docs"
    assert main(["todo", "add", "run tests"]) == "added: run tests"
    assert main(["todo", "list"]) == "2 items: write docs, run tests"
    assert main(["todo", "clear"]) == "cleared"
    assert main(["todo", "list"]) == "0 items: "
    print("10_cli_todo OK")
