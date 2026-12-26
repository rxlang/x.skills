# 标准库：time / datetime
import time
import datetime

t0 = time.time()
assert t0 > 1700000000
time.sleep(0.01)
assert time.time() >= t0

d = datetime.date(2024, 1, 2)
assert d.year == 2024 and d.month == 1 and d.day == 2
dt = datetime.datetime(2020, 1, 2, 3, 4, 5)
assert dt.hour == 3 and dt.minute == 4 and dt.second == 5
print("05_time_datetime OK")
