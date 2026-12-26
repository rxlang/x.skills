# 算法：埃氏筛、欧几里得、快速幂、斐波那契矩阵/迭代、阶乘
def primes(n):
    sieve = [True] * (n + 1)
    sieve[0] = False
    if n >= 1: sieve[1] = False
    i = 2
    while i * i <= n:
        if sieve[i]:
            j = i * i
            while j <= n:
                sieve[j] = False
                j += i
        i += 1
    return [i for i in range(2, n + 1) if sieve[i]]
assert primes(30) == [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]

def gcd(a, b):
    while b: a, b = b, a % b
    return a
assert gcd(48, 18) == 6 and gcd(17, 13) == 1

def pow_mod(a, e, m):
    r = 1
    a = a % m
    while e > 0:
        if e % 2 == 1: r = (r * a) % m
        a = (a * a) % m
        e = e // 2
    return r
assert pow_mod(2, 10, 1000) == 24
assert pow_mod(7, 222, 1337) == 49

def fib(n):
    a, b = 0, 1
    for _ in range(n): a, b = b, a + b
    return a
assert [fib(i) for i in range(8)] == [0, 1, 1, 2, 3, 5, 8, 13]

def fact(n):
    r = 1
    for i in range(2, n + 1): r *= i
    return r
assert fact(20) == 2432902008176640000
print("06_number_theory OK")
