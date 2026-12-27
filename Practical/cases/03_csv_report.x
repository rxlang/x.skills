# cases/03_csv_report.x — CSV 报表：分组汇总 + 统计量（csv/statistics）
import csv
import statistics

raw = csv.write([
    ["team", "member", "score"],
    ["alpha", "ada", "90"],
    ["alpha", "bob", "80"],
    ["beta", "lin", "70"],
    ["beta", "eve", "60"],
    ["beta", "mark", "95"],
])
rows = csv.read(raw)
data = rows[1:]
groups = {}
for row in data:
    team, member, score = row[0], row[1], row[2]
    if team not in groups: groups[team] = []
    groups[team].append(int(score))

summary = []
for team in sorted(list(groups.keys())):
    xs = groups[team]
    summary.append([team, str(len(xs)), str(statistics.mean(xs)), str(max(xs))])
assert summary[0][0] == "alpha" and summary[0][2] == "85.0"
assert summary[1][0] == "beta" and summary[1][3] == "95"
assert csv.read(csv.write(summary)) == summary
print("03_csv_report OK: " + str(summary))
