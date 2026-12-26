import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, defineComponent as _defineComponent, createVNode as _createVNode } from "vue"
import { ref } from 'vue'
import Panel from './Panel.js'

const __sfc__ = _defineComponent({
  __name: "App",
  __scopeId: "data-v-7a506e64",
  components: { Panel },
  setup(__props, { expose: __expose }) {
    const title = ref('hello')
    __expose();
    const __returned__ = { title };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", { class: "app" }, [_createVNode(Panel, { title: _ctx.title, "onUpdate:title": $event => ((_ctx.title) = $event) }, { _: 1 }), _createElementVNode("p", null, "parent: " + _toDisplayString(_ctx.title), 1 /* TEXT */)], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
