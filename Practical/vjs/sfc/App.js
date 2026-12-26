import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, renderList as _renderList, Fragment as _Fragment, withDirectives as _withDirectives, vModelText as _vModelText, defineComponent as _defineComponent, normalizeClass as _normalizeClass } from "vue"
const __default__ = {
  name: 'App',
  props: {
  title: { type: String, default: 'SFC src imports' }
  },
  data() {
  return {
  locale: 'zh',
  dark: false,
  note: '',
  items: ['script', 'template', 'style', 'custom blocks']
  }
  },
  computed: {
  count() {
  return this.items.length
  }
  },
  methods: {
  toggle() {
  this.dark = !this.dark
  },
  pick(v) {
  this.locale = v
  },
  add() {
  this.items.push(this.note)
  this.note = ''
  }
  }
};


const __sfc__ = _defineComponent({
  ...__default__,
  __name: "App",
  __scopeId: "data-v-bcc7104f",
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", { class: _normalizeClass(["app", _normalizeClass({ alt: _ctx.dark })]) }, [_createElementVNode("h2", null, _toDisplayString(_ctx.title), 1 /* TEXT */), _createElementVNode("div", { class: "tools" }, [_createElementVNode("button", { onClick: _ctx.toggle }, "切换配色", 8 /* PROPS */, ["onClick"]), _createElementVNode("button", { onClick: () => _ctx.pick('en') }, "EN", 8 /* PROPS */, ["onClick"]), _createElementVNode("button", { onClick: () => _ctx.pick('zh') }, "ZH", 8 /* PROPS */, ["onClick"]), _withDirectives(_createElementVNode("input", { "onUpdate:modelValue": $event => ((_ctx.note) = $event), placeholder: "add item" }, null, 8 /* PROPS */, ["onUpdate:modelValue"]), [[_vModelText, _ctx.note]]), _createElementVNode("button", { onClick: _ctx.add }, "add", 8 /* PROPS */, ["onClick"])]), _createElementVNode("ul", null, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(_ctx.items, (it, i) => { return (_openBlock(), _createElementBlock("li", { key: i }, _toDisplayString(it), 1 /* TEXT */)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */), (_ctx.note != '' ? _createElementVNode("p", null, "draft: " + _toDisplayString(_ctx.note), 1 /* TEXT */) : _createElementVNode("p", null, "no draft")), _createElementVNode("b", null, _toDisplayString(_ctx.locale) + " · " + _toDisplayString(_ctx.count) + " parts · " + _toDisplayString(_ctx.dark ? 'alt' : 'normal'), 1 /* TEXT */)], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
