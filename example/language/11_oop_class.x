# 11 类、继承、super()、参数属性（private/public/readonly）、特殊方法
class Animal:
    def __init__(self, name, age=0):
        self.name = name
        self.age = age
    def speak(self):
        return "..."
    def __str__(self):
        return f"{self.name}({self.age})"

class Dog(Animal):
    def __init__(self, name, age=0, breed="unknown"):
        super().__init__(name, age)
        self.breed = breed
    def speak(self):
        return "wang"
    def __str__(self):
        return f"{self.name}({self.age})"

d = Dog("Rex", 3, "husky")
assert d.speak() == "wang" and d.__str__() == "Rex(3)" and isinstance(d, Animal)

# 参数属性：构造参数直接声明可见性 / 只读
class Config:
    def __init__(self, public host, private token, readonly version=1):
        pass
cfg = Config("127.0.0.1", "secret", 2)
assert cfg.host == "127.0.0.1" and cfg.version == 2
# readonly 仅声明语义；本版本对自定义类属性不强制拦截赋值

# 运算符重载
class Vec:
    def __init__(self, x, y): self.x, self.y = x, y
    def __add__(self, o): return Vec(self.x + o.x, self.y + o.y)
    def __eq__(self, o): return self.x == o.x and self.y == o.y
    def __repr__(self): return f"Vec({self.x},{self.y})"
assert Vec(1, 2) + Vec(3, 4) == Vec(4, 6)
print("11_oop_class OK")
