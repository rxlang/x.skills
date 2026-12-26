import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, createCommentVNode as _createCommentVNode, toDisplayString as _toDisplayString, renderList as _renderList, Fragment as _Fragment, withDirectives as _withDirectives, vModelText as _vModelText, defineComponent as _defineComponent } from "vue"
import { ref } from 'vue'

const __sfc__ = _defineComponent({
  __name: "Todo",
  __scopeId: "data-v-0c058a03",
  setup(__props, { expose: __expose }) {
    const items = ref(['alpha', 'beta'])
    const text = ref('')
    const ok = ref(true)
    function add() { items.value.push(text.value) }
    __expose();
    const __returned__ = { items, text, ok, add };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", { class: "todo" }, [_withDirectives(_createElementVNode("input", { "onUpdate:modelValue": $event => ((_ctx.text) = $event), onClick: _ctx.add }, null, 8 /* PROPS */, ["onUpdate:modelValue", "onClick"]), [[_vModelText, _ctx.text]]), _createElementVNode("ul", null, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(_ctx.items, (item) => { return (_openBlock(), _createElementBlock("li", null, _toDisplayString(item), 1 /* TEXT */)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */), (_ctx.ok ? _createElementVNode("p", null, "ready") : _createCommentVNode("v-if", true))], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
