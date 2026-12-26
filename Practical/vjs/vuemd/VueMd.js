import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, renderList as _renderList, Fragment as _Fragment, withDirectives as _withDirectives, vModelText as _vModelText, vShow as _vShow, defineComponent as _defineComponent, normalizeClass as _normalizeClass } from "vue"
const __default__ = {
  name: 'VueMd',
  props: {
  heading: { type: String, default: '纯 Vue · 夜间 Markdown' }
  },
  data() {
  return {
  theme: 'night',
  raw: [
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
  ].join('\n')
  }
  },
  computed: {
  blocks() {
  return this.parse(this.raw)
  },
  count() {
  return this.blocks.length
  }
  },
  methods: {
  toggleTheme() {
  this.theme = this.theme == 'night' ? 'day' : 'night'
  },
  setTheme(v) {
  this.theme = v
  },
  inline(s) {
  s = s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
  return s.replace(/\*\*([^*]+)\*\*/g, '<strong class="md-b">$1</strong>')
  },
  splitRow(line) {
  let t = line.trim()
  if (t.indexOf('|') == 0) t = t.slice(1)
  if (t.lastIndexOf('|') == t.length - 1) t = t.slice(0, -1)
  return t.split('|').map(c => this.inline(c.trim()))
  },
  isSep(line) {
  return line.indexOf('-') >= 0 && /^\s*\|?[\s:\-|]+\|?\s*$/.test(line)
  },
  parse(md) {
  const out = []
  const lines = md.split('\n')
  let i = 0
  while (i < lines.length) {
  const t = lines[i].trim()
  if (t == '') { i = i + 1; continue }
  const h = /^(#{1,3})\s+(.*)$/.exec(t)
  if (h) {
  out.push({ type: 'h' + h[1].length, html: this.inline(h[2]) })
  i = i + 1
  continue
  }
  if (t.indexOf('|') >= 0 && i + 1 < lines.length && this.isSep(lines[i + 1])) {
  const head = this.splitRow(t)
  i = i + 2
  const rows = []
  while (i < lines.length && lines[i].trim() != '' && lines[i].indexOf('|') >= 0) {
  rows.push(this.splitRow(lines[i]))
  i = i + 1
  }
  out.push({ type: 'table', head: head, rows: rows })
  continue
  }
  out.push({ type: 'p', html: this.inline(t) })
  i = i + 1
  }
  return out
  }
  }
};


const __sfc__ = _defineComponent({
  ...__default__,
  __name: "VueMd",
  __scopeId: "data-v-0c0acfcb",
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", { class: _normalizeClass(["wrap", _normalizeClass({ day: _ctx.theme == 'day' })]) }, [_createElementVNode("h2", { class: "bar" }, _toDisplayString(_ctx.heading), 1 /* TEXT */), _createElementVNode("div", { class: "tools" }, [_createElementVNode("button", { onClick: _ctx.toggleTheme }, "切换主题", 8 /* PROPS */, ["onClick"]), _createElementVNode("button", { onClick: () => _ctx.setTheme('night') }, "夜间", 8 /* PROPS */, ["onClick"]), _createElementVNode("button", { onClick: () => _ctx.setTheme('day') }, "日间", 8 /* PROPS */, ["onClick"]), _createElementVNode("span", { class: "hint" }, _toDisplayString(_ctx.theme == 'night' ? '夜间' : '日间'), 1 /* TEXT */)]), _withDirectives(_createElementVNode("textarea", { "onUpdate:modelValue": $event => ((_ctx.raw) = $event) }, null, 8 /* PROPS */, ["onUpdate:modelValue"]), [[_vModelText, _ctx.raw]]), _withDirectives(_createElementVNode("div", { class: "md" }, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(_ctx.blocks, (b, bi) => { return (_openBlock(), _createElementBlock("div", { key: bi, class: "blk" }, [(b.type == 'h1' ? _createElementVNode("h1", { innerHTML: b.html }, null) : (b.type == 'h2' ? _createElementVNode("h2", { innerHTML: b.html }, null) : (b.type == 'h3' ? _createElementVNode("h3", { innerHTML: b.html }, null) : (b.type == 'p' ? _createElementVNode("p", { innerHTML: b.html }, null) : (b.type == 'table' ? _createElementVNode("table", null, [_createElementVNode("thead", null, [_createElementVNode("tr", null, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(b.head, (h, hi) => { return (_openBlock(), _createElementBlock("th", { key: hi, innerHTML: h }, null)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */)], -2 /* BAIL */), _createElementVNode("tbody", null, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(b.rows, (r, ri) => { return (_openBlock(), _createElementBlock("tr", { key: ri }, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(r, (c, ci) => { return (_openBlock(), _createElementBlock("td", { key: ci, innerHTML: c }, null)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */)], -2 /* BAIL */) : _createElementVNode("p", null, "unknown block"))))))], -2 /* BAIL */)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */), [[_vShow, _ctx.count > 0]]), _createElementVNode("b", null, _toDisplayString(_ctx.count) + " blocks · " + _toDisplayString(_ctx.theme), 1 /* TEXT */)], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
