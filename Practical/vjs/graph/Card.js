import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, defineComponent as _defineComponent, renderSlot as _renderSlot } from "vue"

const __sfc__ = _defineComponent({
  __name: "Card",
  __scopeId: "data-v-006801f1",
  props: { title: { type: String, default: 'card' } },
  setup(__props, { expose: __expose }) {
    const props = __props;
    __expose();
    const __returned__ = { props };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", { class: "card" }, [_createElementVNode("header", { class: "card-head" }, [_renderSlot(_ctx.$slots, "header", {}, () => [_toDisplayString(_ctx.title)])], -2 /* BAIL */), _createElementVNode("section", { class: "card-body" }, [_renderSlot(_ctx.$slots, "default", {}, () => ["card fallback"])], -2 /* BAIL */)], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
