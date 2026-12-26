import { openBlock as _openBlock, createElementBlock as _createElementBlock, toDisplayString as _toDisplayString, defineComponent as _defineComponent } from "vue"
import { ref } from 'vue'

const __sfc__ = _defineComponent({
  __name: "Greet",
  setup(__props, { expose: __expose }) {
    const count = ref(0)
    function bump() { count.value = count.value + 1 }
    __expose();
    const __returned__ = { count, bump };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("button", { onClick: _ctx.bump }, "clicked " + _toDisplayString(_ctx.count), 9 /* TEXT, PROPS */, ["onClick"]))
}
__sfc__.render = render;
export default __sfc__;
