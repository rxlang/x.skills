import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, defineComponent as _defineComponent, mergeProps as _mergeProps, guardReactiveProps as _guardReactiveProps, createVNode as _createVNode, withCtx as _withCtx } from "vue"
import List from './List.js'
import { useModel as _useModel } from "vue"

const __sfc__ = _defineComponent({
  __name: "Panel",
  __scopeId: "data-v-29f0f446",
  props: { "title": {} },
  emits: ["update:title"],
  components: { List },
  setup(__props, { expose: __expose, emit: __emit }) {
    const t = _useModel(__props, "title")
    const box = { id: 'panel-box', 'data-kind': 'slot-demo' }
    __expose();
    const __returned__ = { t, box };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", _mergeProps(_guardReactiveProps(_ctx.box), { class: "panel" }), [_createElementVNode("h3", null, _toDisplayString(_ctx.t), 1 /* TEXT */), _createElementVNode("button", { onClick: () => _ctx.t = _ctx.t + '!' }, "bump", 8 /* PROPS */, ["onClick"]), _createVNode(List, { items: ['a', 'b', 'c'] }, { "row": _withCtx(({ item, i }) => [_createElementVNode("em", null, _toDisplayString(i) + ":" + _toDisplayString(item), 1 /* TEXT */)]), "default": _withCtx(({ total }) => [_createElementVNode("small", null, "total " + _toDisplayString(total), 1 /* TEXT */)]), _: 1 })], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
