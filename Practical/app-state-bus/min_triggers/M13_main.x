import M13_bus
from M13_bus import n
print("同一个对象:", M13_bus.n == n)
M13_bus.n.value = 67
print("从另一路读:", n.value)
