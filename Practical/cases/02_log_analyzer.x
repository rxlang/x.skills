# cases/02_log_analyzer.x — 日志分析器：正则提取 + 分组计数 + 报表
import re

LOG = """2026-12-27 10:00:01 INFO  user=ada action=login
2026-12-27 10:00:02 WARN  user=bob action=retry
2026-12-27 10:00:03 ERROR user=ada action=timeout
2026-12-27 10:00:04 INFO  user=lin action=login
2026-12-27 10:00:05 ERROR user=bob action=timeout
2026-12-27 10:00:06 INFO  user=ada action=login"""

line_re = re.compile(r"\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2} (INFO|WARN|ERROR) +user=(\w+) +action=(\w+)")
levels, users, actions = {}, {}, {}
for line in LOG.splitlines():
    m = line_re.search(line)
    if m == None: continue
    lv, us, ac = m.group(1), m.group(2), m.group(3)
    levels[lv] = levels.get(lv, 0) + 1
    users[us] = users.get(us, 0) + 1
    actions[ac] = actions.get(ac, 0) + 1

assert levels == {"INFO": 3, "WARN": 1, "ERROR": 2}
assert users == {"ada": 3, "bob": 2, "lin": 1}
assert actions == {"login": 3, "timeout": 2, "retry": 1}

top_user = sorted(list(users.items()), key=lambda kv: -kv[1])[0]
assert top_user == ("ada", 3)
print("02_log_analyzer OK: " + str(levels))
