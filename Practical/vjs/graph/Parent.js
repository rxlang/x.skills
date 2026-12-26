import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, renderList as _renderList, Fragment as _Fragment, withDirectives as _withDirectives, vModelText as _vModelText, vShow as _vShow, defineComponent as _defineComponent, createVNode as _createVNode, withCtx as _withCtx, resolveDynamicComponent as _resolveDynamicComponent } from "vue"
import { ref } from 'vue'
import Child from './Child.js'
import Card from './Card.js'

const __sfc__ = _defineComponent({
  __name: "Parent",
  __scopeId: "data-v-6221383b",
  components: { Child, Card },
  setup(__props, { expose: __expose }) {
    const msg = ref('hello')
    const num = ref(0)
    const which = ref('Child')
    const list = ref({ a: 1, b: 2 })
    const shown = ref(true)
    __expose();
    const __returned__ = { msg, num, which, list, shown };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", { class: "app" }, [_createElementVNode("h2", null, _toDisplayString(_ctx.which) + " / " + _toDisplayString(_ctx.msg), 1 /* TEXT */), _createVNode(Card, { title: "graph demo" }, { "header": _withCtx(() => [_createElementVNode("b", { class: "tag" }, "slot: " + _toDisplayString(_ctx.which), 1 /* TEXT */)]), default: _withCtx(() => [_createVNode(Child, { modelValue: _ctx.msg, "onUpdate:modelValue": $event => ((_ctx.msg) = $event) }, { "extra": _withCtx(() => [_createElementVNode("em", null, "from parent slot")]), _: 1 })]), _: 1 }), _createElementVNode("div", { class: "row" }, [_withDirectives(_createElementVNode("input", { "onUpdate:modelValue": $event => ((_ctx.msg) = $event), placeholder: "trim" }, null, 8 /* PROPS */, ["onUpdate:modelValue"]), [[_vModelText, _ctx.msg, void 0, { "trim": true }]]), _withDirectives(_createElementVNode("input", { "onUpdate:modelValue": $event => ((_ctx.num) = $event), type: "number" }, null, 8 /* PROPS */, ["onUpdate:modelValue"]), [[_vModelText, _ctx.num, void 0, { "number": true }]]), _withDirectives(_createElementVNode("input", { "onUpdate:modelValue": $event => ((_ctx.msg) = $event) }, null, 8 /* PROPS */, ["onUpdate:modelValue"]), [[_vModelText, _ctx.msg, void 0, { "lazy": true }]])]), _createElementVNode("button", { onClick: () => _ctx.which = _ctx.which == 'Child' ? 'Card' : 'Child' }, "switch", 8 /* PROPS */, ["onClick"]), _createElementVNode("button", { onClick: () => _ctx.shown = !_ctx.shown }, "toggle show", 8 /* PROPS */, ["onClick"]), _withDirectives(_createVNode((_resolveDynamicComponent(_ctx.which)), { title: "dynamic" }, { _: 1 }), [[_vShow, _ctx.shown]]), _createElementVNode("ul", null, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(_ctx.list, (v, k, i) => { return (_openBlock(), _createElementBlock("li", { key: k }, _toDisplayString(i) + ":" + _toDisplayString(k) + "=" + _toDisplayString(v), 1 /* TEXT */)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */), _createElementVNode("p", { textContent: _ctx.msg }, null), _createElementVNode("b", null, _toDisplayString(_ctx.num) + " / " + _toDisplayString(_ctx.msg) + " / " + _toDisplayString(_ctx.shown), 1 /* TEXT */)], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
