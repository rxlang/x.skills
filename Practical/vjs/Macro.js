import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, defineComponent as _defineComponent, mergeProps as _mergeProps, guardReactiveProps as _guardReactiveProps, normalizeClass as _normalizeClass, normalizeStyle as _normalizeStyle } from "vue"
import { computed } from 'vue'
const __default__ = {
  name: 'MacroCard',
  inheritAttrs: false
};


const __sfc__ = _defineComponent({
  ...__default__,
  ...{ customOption: true },
  __name: "Macro",
  __scopeId: "data-v-84da43a9",
  props: { label: String, count: { default: 1 } },
  emits: ['ping'],
  setup(__props, { expose: __expose, emit: __emit }) {
    const props = __props;
    const emit = __emit;
    const ping = () => emit('ping')
    const extra = computed(() => props.label + '!')
    const attrs = { title: 'from v-bind' }
    const cls = 'card'
    const sty = { color: '#42b883' }
    __expose({ ping });
    const __returned__ = { props, emit, ping, extra, attrs, cls, sty };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", _mergeProps(_guardReactiveProps(_ctx.attrs), { class: _normalizeClass(_ctx.cls), style: _normalizeStyle(_ctx.sty) }), [_createElementVNode("h2", null, _toDisplayString(_ctx.props.label), 1 /* TEXT */), _createElementVNode("button", { onClick: _ctx.ping }, "ping " + _toDisplayString(_ctx.props.count), 9 /* TEXT, PROPS */, ["onClick"]), _createElementVNode("span", null, _toDisplayString(_ctx.extra), 1 /* TEXT */)], 16 /* FULL_PROPS */))
}
__sfc__.render = render;
export default __sfc__;
