import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, renderList as _renderList, Fragment as _Fragment, withDirectives as _withDirectives, vModelText as _vModelText, defineComponent as _defineComponent } from "vue"
import { ref, computed } from 'vue'

const __sfc__ = _defineComponent({
  __name: "Md",
  __scopeId: "data-v-a03daa2e",
  setup(__props, { expose: __expose }) {
    const raw = ref([
    '# 夜间模式',
    '',
    '这是一个 **粗体** 词和另一个 **加亮** 词。',
    '',
    '## 二级标题',
    '普通段落，支持 **行内强调**。',
    '',
    '## 特性表',
    '| 语法 | 含义 | 状态 |',
    '| --- | :---: | ---: |',
    '| # | 一级标题 | 支持 |',
    '| ## | 二级标题 | 支持 |',
    '| **x** | 粗体 | 支持 |',
    '| 转义 | 表格 | 支持 |',
    '',
    '### 三级标题',
    '改上面的文本框，下面的渲染会跟着变。'
    ].join('\n'))
    const blocks = computed(() => parse(raw.value))
    function inline(s) {
    s = s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
    return s.replace(/\*\*([^*]+)\*\*/g, '<strong class="md-b">$1</strong>')
    }
    function splitRow(line) {
    let t = line.trim()
    if (t.indexOf('|') == 0) t = t.slice(1)
    if (t.lastIndexOf('|') == t.length - 1) t = t.slice(0, -1)
    return t.split('|').map(c => inline(c.trim()))
    }
    function isSep(line) {
    return line.indexOf('-') >= 0 && /^\s*\|?[\s:\-|]+\|?\s*$/.test(line)
    }
    function parse(md) {
    const out = []
    const lines = md.split('\n')
    let i = 0
    while (i < lines.length) {
    const t = lines[i].trim()
    if (t == '') { i = i + 1; continue }
    const h = /^(#{1,3})\s+(.*)$/.exec(t)
    if (h) {
    out.push({ type: 'h' + h[1].length, html: inline(h[2]) })
    i = i + 1
    continue
    }
    if (t.indexOf('|') >= 0 && i + 1 < lines.length && isSep(lines[i + 1])) {
    const head = splitRow(t)
    i = i + 2
    const rows = []
    while (i < lines.length && lines[i].trim() != '' && lines[i].indexOf('|') >= 0) {
    rows.push(splitRow(lines[i]))
    i = i + 1
    }
    out.push({ type: 'table', head: head, rows: rows })
    continue
    }
    out.push({ type: 'p', html: inline(t) })
    i = i + 1
    }
    return out
    }
    __expose();
    const __returned__ = { raw, blocks, inline, splitRow, isSep, parse };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", { class: "md-wrap" }, [_createElementVNode("h2", null, "Vue 夜间配色 · 简易 Markdown"), _withDirectives(_createElementVNode("textarea", { "onUpdate:modelValue": $event => ((_ctx.raw) = $event) }, null, 8 /* PROPS */, ["onUpdate:modelValue"]), [[_vModelText, _ctx.raw]]), _createElementVNode("div", { class: "md" }, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(_ctx.blocks, (b) => { return (_openBlock(), _createElementBlock("div", { class: "md-block" }, [(b.type == 'h1' ? _createElementVNode("h1", { innerHTML: b.html }, null) : (b.type == 'h2' ? _createElementVNode("h2", { innerHTML: b.html }, null) : (b.type == 'h3' ? _createElementVNode("h3", { innerHTML: b.html }, null) : (b.type == 'p' ? _createElementVNode("p", { innerHTML: b.html }, null) : (b.type == 'table' ? _createElementVNode("table", null, [_createElementVNode("thead", null, [_createElementVNode("tr", null, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(b.head, (h) => { return (_openBlock(), _createElementBlock("th", { innerHTML: h }, null)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */)], -2 /* BAIL */), _createElementVNode("tbody", null, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(b.rows, (r) => { return (_openBlock(), _createElementBlock("tr", null, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(r, (c) => { return (_openBlock(), _createElementBlock("td", { innerHTML: c }, null)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */)], -2 /* BAIL */) : _createElementVNode("p", null, "unknown block"))))))], -2 /* BAIL */)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */), _createElementVNode("b", null, "blocks " + _toDisplayString(_ctx.blocks.length), 1 /* TEXT */)], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
