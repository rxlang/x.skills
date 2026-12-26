# 算法：KMP 前缀函数、最长回文子串、Trie 前缀树
def prefix_fn(s):
    pi = [0] * len(s)
    for i in range(1, len(s)):
        j = pi[i - 1]
        while j > 0 and s[i] != s[j]: j = pi[j - 1]
        if s[i] == s[j]: j += 1
        pi[i] = j
    return pi

def kmp(text, pat):
    if pat == "": return 0
    pi = prefix_fn(pat); j = 0
    for i, c in enumerate(text):
        while j > 0 and c != pat[j]: j = pi[j - 1]
        if c == pat[j]: j += 1
        if j == len(pat): return i - len(pat) + 1
    return -1
assert kmp("ababcaabababaa", "abab") == 0
assert kmp("hello world", "world") == 6
assert kmp("abc", "xyz") == -1

def longest_palindrome(s):
    best = ""
    for i in range(len(s)):
        for l, r in [(i, i), (i, i + 1)]:
            while l >= 0 and r < len(s) and s[l] == s[r]:
                l -= 1; r += 1
            if r - l - 1 > len(best): best = s[l + 1:r]
    return best
assert longest_palindrome("babad") in ["bab", "aba"]

class Trie:
    def __init__(self): self.root = {}
    def insert(self, w):
        node = self.root
        for c in w:
            if c not in node: node[c] = {}
            node = node[c]
        node["#"] = True
    def search(self, w):
        node = self.root
        for c in w:
            if c not in node: return False
            node = node[c]
        return "#" in node
t = Trie()
for w in ["to", "tea", "ted", "ten", "in", "inn"]: t.insert(w)
assert t.search("tea") and t.search("inn") and not t.search("te")
print("05_strings_algo OK")
