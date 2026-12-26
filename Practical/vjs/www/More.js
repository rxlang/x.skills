import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, renderList as _renderList, Fragment as _Fragment, withDirectives as _withDirectives, vModelText as _vModelText, vModelCheckbox as _vModelCheckbox, vModelRadio as _vModelRadio, vModelSelect as _vModelSelect, toHandlers as _toHandlers, defineComponent as _defineComponent, mergeProps as _mergeProps, vModelDynamic as _vModelDynamic } from "vue"
const __default__ = {
  name: 'More',
  data() {
  return {
  ok: true,
  items: ['aa', 'bb'],
  flag: false,
  pick: 'a',
  kind: 'text',
  val: '',
  msg: '  hello  ',
  v: 'X',
  k: 'hoverbox',
  hits: 0,
  over: 0
  }
  },
  computed: {
  hs() {
  return { mouseover: this.onOver, mouseout: this.onOut }
  }
  },
  methods: {
  onOver() { this.over = this.over + 1 },
  onOut() { this.over = this.over + 10 },
  bump() { this.hits = this.hits + 1 },
  flip() { this.ok = !this.ok },
  swap() { this.kind = this.kind == 'text' ? 'checkbox' : 'text' }
  }
};


const __sfc__ = _defineComponent({
  ...__default__,
  __name: "More",
  __scopeId: "data-v-afea7085",
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", { class: "more" }, [_createElementVNode("button", { id: "flip", onClick: _ctx.flip }, "flip", 8 /* PROPS */, ["onClick"]), (_ctx.ok ? (_openBlock(), _createElementBlock(_Fragment, { key: 1 }, [_createElementVNode("p", { class: "a" }, "A1"), _createElementVNode("p", { class: "a" }, "A2")], 64 /* STABLE_FRAGMENT */)) : (_openBlock(), _createElementBlock(_Fragment, { key: 0 }, [_createElementVNode("p", { class: "b" }, "B1")], 64 /* STABLE_FRAGMENT */))), _createElementVNode("ul", { id: "list" }, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(_ctx.items, (x, i) => { return (_openBlock(), _createElementBlock(_Fragment, { key: i }, [_createElementVNode("li", null, _toDisplayString(x), 1 /* TEXT */), _createElementVNode("li", null, _toDisplayString(i), 1 /* TEXT */)], 64 /* STABLE_FRAGMENT */)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */), _createElementVNode("label", null, [_withDirectives(_createElementVNode("input", { id: "cb", type: "checkbox", "onUpdate:modelValue": $event => ((_ctx.flag) = $event) }, null, 8 /* PROPS */, ["onUpdate:modelValue"]), [[_vModelCheckbox, _ctx.flag]]), "flag " + _toDisplayString(_ctx.flag)]), _createElementVNode("label", null, [_withDirectives(_createElementVNode("input", { type: "radio", "onUpdate:modelValue": $event => ((_ctx.pick) = $event), value: "a" }, null, 8 /* PROPS */, ["onUpdate:modelValue"]), [[_vModelRadio, _ctx.pick]]), "a"]), _createElementVNode("label", null, [_withDirectives(_createElementVNode("input", { type: "radio", "onUpdate:modelValue": $event => ((_ctx.pick) = $event), value: "b" }, null, 8 /* PROPS */, ["onUpdate:modelValue"]), [[_vModelRadio, _ctx.pick]]), "b"]), _withDirectives(_createElementVNode("select", { id: "sel", "onUpdate:modelValue": $event => ((_ctx.pick) = $event) }, [_createElementVNode("option", { value: "a" }, "A"), _createElementVNode("option", { value: "b" }, "B")], 8 /* PROPS */, ["onUpdate:modelValue"]), [[_vModelSelect, _ctx.pick]]), _createElementVNode("p", { id: "pick" }, "pick " + _toDisplayString(_ctx.pick), 1 /* TEXT */), _createElementVNode("button", { id: "swap", onClick: _ctx.swap }, "swap", 8 /* PROPS */, ["onClick"]), _withDirectives(_createElementVNode("input", { id: "dyn", type: _ctx.kind, "onUpdate:modelValue": $event => ((_ctx.val) = $event) }, null, 8 /* PROPS */, ["type", "onUpdate:modelValue"]), [[_vModelDynamic, _ctx.val]]), _createElementVNode("p", { id: "val" }, "val " + _toDisplayString(_ctx.val), 1 /* TEXT */), _withDirectives(_createElementVNode("textarea", { id: "ta", "onUpdate:modelValue": $event => ((_ctx.msg) = $event) }, null, 8 /* PROPS */, ["onUpdate:modelValue"]), [[_vModelText, _ctx.msg, void 0, { "lazy": true, "trim": true }]]), _createElementVNode("p", { id: "msg" }, "msg " + _toDisplayString(_ctx.msg), 1 /* TEXT */), _createElementVNode("div", _mergeProps(_toHandlers(_ctx.hs), { id: "hoverbox", dataFooBar: _ctx.v, ".value": _ctx.v, "^title": _ctx.v }), "over " + _toDisplayString(_ctx.over), 17 /* TEXT, FULL_PROPS */), _createElementVNode("button", { id: "once", onClickOnceCapture: _ctx.bump }, "once", 8 /* PROPS */, ["onClickOnceCapture"]), _createElementVNode("p", { id: "hits" }, "hits " + _toDisplayString(_ctx.hits), 1 /* TEXT */)], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
