import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, renderList as _renderList, Fragment as _Fragment, defineComponent as _defineComponent, renderSlot as _renderSlot } from "vue"

const __sfc__ = _defineComponent({
  __name: "List",
  __scopeId: "data-v-ef3f2f2b",
  props: { items: { type: Array, default: () => [] } },
  setup(__props, { expose: __expose }) {
    const props = __props;
    __expose();
    const __returned__ = { props };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("ul", { class: "list" }, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(_ctx.items, (it, idx) => { return (_openBlock(), _createElementBlock("li", { key: idx }, [_renderSlot(_ctx.$slots, "row", { item: it, i: idx }, () => [_createElementVNode("b", { class: "fb" }, "fallback " + _toDisplayString(idx), 1 /* TEXT */)])], -2 /* BAIL */)) }), 256 /* UNKEYED_FRAGMENT */)), _renderSlot(_ctx.$slots, "default", { total: _ctx.items.length }, () => [_createElementVNode("i", { class: "fb" }, "no total")])], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
