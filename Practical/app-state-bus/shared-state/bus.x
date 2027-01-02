# bus.x — 单一真源：状态、派生、动作、实例、日志全放在这里
import class app.*

title = ref("空气清单")
tasks = ref(["写示例", "跑回归"])
left = computed(lambda: len(tasks.value))
log = ref([])

def add(name):
    tasks.value = tasks.value + [name]
    return left.value

def snapshot():
    return {"title": title.value, "left": left.value,
            "tasks": tasks.value, "log": log.value}

tpl = "<state><h>{{ title.value }} · {{ left.value }}</h>"
tpl = tpl + "<ul><li v-for='x in tasks.value'>{{ x }}</li></ul></state>"
tree_app = create_app({"setup": lambda: {"title": title, "tasks": tasks, "left": left},
                       "template": tpl})
tree_app.mount("#")
