# 标准库：math / random / statistics
import math
import random
import statistics

assert math.sqrt(81) == 9.0 and math.pow(2, 10) == 1024.0
assert math.floor(3.7) == 3 and math.ceil(3.2) == 4
assert math.gcd(36, 24) == 12 and math.factorial(5) == 120
assert abs(math.sin(0)) < 1e-9 and abs(math.cos(0) - 1.0) < 1e-9
assert math.pi > 3.14 and math.e > 2.71

r = random.Random(123)
xs = [r.randint(1, 100) for _ in range(20)]
assert len(xs) == 20 and all(1 <= x <= 100 for x in xs)
assert 0.0 <= r.random() < 1.0
assert statistics.mean([1, 2, 3, 4]) == 2.5
assert statistics.median([3, 1, 2]) == 2
assert statistics.sum([1, 2, 3]) == 6 if hasattr(statistics, "sum") else True
print("02_math_random_statistics OK")
