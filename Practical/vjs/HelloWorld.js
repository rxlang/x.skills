import { openBlock as _openBlock, createElementBlock as _createElementBlock, toDisplayString as _toDisplayString, defineComponent as _defineComponent } from "vue"
import { ref } from 'vue'

const __sfc__ = _defineComponent({
  __name: "HelloWorld",
  __scopeId: "data-v-0605fed2",
  setup(__props, { expose: __expose }) {
    const message = ref('Hello World!')
    __expose();
    const __returned__ = { message };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("h1", null, _toDisplayString(_ctx.message), 1 /* TEXT */))
}
__sfc__.render = render;
export default __sfc__;
