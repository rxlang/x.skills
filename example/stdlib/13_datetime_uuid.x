# 标准库：datetime / uuid / time / statistics
import datetime
import uuid
import statistics
import time

d = datetime.date(2026, 12, 27)
assert d.year == 2026 and d.month == 12 and d.day == 27
assert d.isoformat().startswith("2026-12-27")

u = uuid.uuid4()
assert len(str(u)) == 36
assert str(uuid.uuid5(uuid.NAMESPACE_DNS, "rxlang.dev")) == str(uuid.uuid5(uuid.NAMESPACE_DNS, "rxlang.dev"))

assert statistics.mean([1, 2, 3, 4]) == 2.5
assert statistics.median([3, 1, 2]) == 2
assert isinstance(time.time(), float)
print("13_datetime_uuid OK")
