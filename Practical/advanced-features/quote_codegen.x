# advanced-features/quote_codegen.x — 用 quote + sourcemap 生成带映射的 JS 代码
import quote
import sourcemap

sm = sourcemap.SourceMap("generated.js")
sm.set_source_content("model.x", "FUNCTION add(a, b) RETURN a + b")

lines = []
for name, body in [("add", "a + b"), ("sub", "a - b"), ("mul", "a * b")]:
    frag = quote.template("export function @{name:ident}(a, b) { return @{body:raw}; }",
                          {"name": name, "body": body})
    lines.append(frag.text)
    sm.add_mapping(len(lines), 1, 1, 1, "model.x", name)

code = "\\n".join(lines) + "\\n"
assert "export function add(a, b) { return a + b; }" in code
assert "export function mul" in code
assert len(sm.sources()) == 1 and len(sm.names()) == 3 and len(sm.mappings()) > 0
import json
v3 = json.loads(sm.to_dict())
assert v3["version"] == 3 and v3["file"] == "generated.js"
print("quote_codegen OK")
