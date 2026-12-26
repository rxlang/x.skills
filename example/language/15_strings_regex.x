# 15 字符串、textwrap 与 re（跨行、flags、{{ }}、转义、码点偏移）
import textwrap
import re

s = "  Hello, 世界  "
assert s.strip() == "Hello, 世界"
assert s.strip().upper().lower() == s.strip().lower()
assert "a,b,c".split(",") == ["a", "b", "c"]
assert "-".join(["a", "b"]) == "a-b"
assert "a=1".partition("=") == ("a", "=", "1")
assert "abc".replace("b", "X") == "aXc"
name = "Ada"
assert f"姓名={name}, 分数={90+5}" == "姓名=Ada, 分数=95"
assert "{0}, {1}".format("a", "b") == "a, b"

wrapped = textwrap.wrap("one two three four", 7)
assert wrapped == ["one two", "three", "four"]

# re：flags、跨行、花括号转义
assert re.findall(r"^line\d", "line1\nline2", re.MULTILINE) == ["line1", "line2"]
m = re.search(r"a.b", "a\nb", re.DOTALL)
assert m != None and m.group() == "a\nb"
assert re.findall(r"\{\{(\w+)\}\}", "Hi {{name}}!") == ["name"]
assert re.findall(r"[a-z]+", "AbC dEf", re.IGNORECASE) == ["AbC", "dEf"]
assert re.sub(r"\d+", "#", "ab12cd34") == "ab#cd#"

# 匹配偏移为码点语义，与切片一致
m2 = re.search("世界", "你好世界")
assert m2.start() == 2 and "你好世界"[m2.start():m2.end()] == "世界"
print("15_strings_regex OK")
