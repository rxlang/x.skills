import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, renderList as _renderList, Fragment as _Fragment, withModifiers as _withModifiers, defineComponent as _defineComponent, normalizeClass as _normalizeClass } from "vue"
import { ref } from 'vue'

const __sfc__ = _defineComponent({
  __name: "Palette",
  __scopeId: "data-v-58cbd9d3",
  setup(__props, { expose: __expose }) {
    const colors = ref(['#42b883', '#e96900', '#35495e'])
    const active = ref(0)
    const note = ref('pick one')
    const show = ref(true)
    function pick(e) {
    const c = e.target.title
    active.value = colors.value.indexOf(c)
    note.value = 'picked ' + c
    }
    function toggle() { show.value = !show.value }
    __expose({ pick, toggle });
    const __returned__ = { colors, active, note, show, pick, toggle };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", { class: _normalizeClass(["palette", _normalizeClass(_ctx.active == 0 ? 'first' : 'other')]) }, [_createElementVNode("button", { onClick: _withModifiers(_ctx.toggle, ["prevent"]) }, "toggle", 8 /* PROPS */, ["onClick"]), (_ctx.show ? _createElementVNode("div", null, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(_ctx.colors, (c) => { return (_openBlock(), _createElementBlock("span", { title: c, onClick: _ctx.pick }, _toDisplayString(c), 9 /* TEXT, PROPS */, ["title", "onClick"])) }), 256 /* UNKEYED_FRAGMENT */)), _createElementVNode("p", null, _toDisplayString(_ctx.note), 1 /* TEXT */)], -2 /* BAIL */) : _createElementVNode("p", null, "hidden")), _createElementVNode("b", null, "active " + _toDisplayString(_ctx.active), 1 /* TEXT */)], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
