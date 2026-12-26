import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, defineComponent as _defineComponent, renderSlot as _renderSlot } from "vue"
import { useModel as _useModel } from "vue"

const __sfc__ = _defineComponent({
  __name: "Child",
  __scopeId: "data-v-bf7f3dd5",
  props: { "modelValue": {} },
  emits: ["update:modelValue"],
  setup(__props, { expose: __expose, emit: __emit }) {
    const text = _useModel(__props, "modelValue")
    __expose();
    const __returned__ = { text };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", { class: "child" }, [_createElementVNode("span", null, ["child got:", _createElementVNode("strong", null, _toDisplayString(_ctx.text), 1 /* TEXT */)]), _createElementVNode("button", { onClick: () => _ctx.text = _ctx.text + '!' }, "bump", 8 /* PROPS */, ["onClick"]), _renderSlot(_ctx.$slots, "extra", {}, () => [_createElementVNode("i", null, "child fallback")])], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
