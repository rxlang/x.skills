import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, renderList as _renderList, Fragment as _Fragment, withDirectives as _withDirectives, vModelText as _vModelText, withModifiers as _withModifiers, withKeys as _withKeys, setBlockTracking as _setBlockTracking, withMemo as _withMemo, defineComponent as _defineComponent, mergeProps as _mergeProps, guardReactiveProps as _guardReactiveProps, normalizeStyle as _normalizeStyle } from "vue"
import { ref, computed } from 'vue'

const __sfc__ = _defineComponent({
  ...{ appKind: 'counter' },
  __name: "Counter",
  __scopeId: "data-v-9a64e3b8",
  props: { title: String },
  emits: ['reset'],
  setup(__props, { expose: __expose, emit: __emit }) {
    const props = __props;
    const emit = __emit;
    const text = ref('')
    const items = ref(['alpha', 'beta'])
    const hits = ref(0)
    const state = ref('idle')
    const keyName = ref('title')
    const keyVal = ref('dynamic')
    const memoA = ref(1)
    const frozen = ref('frozen-by-v-once')
    const dyn = { 'data-note': 'from-v-bind' }
    const tone = { color: '#42b883' }
    function add() { items.value.push(text.value); text.value = '' }
    function bump() { hits.value = hits.value + 1 }
    function resetAll() { hits.value = 0; items.value = []; emit('reset') }
    function setState(v) { state.value = v }
    function setMemo(v) { memoA.value = v }
    function setKey(k, v) { keyName.value = k; keyVal.value = v }
    function setFrozen(v) { frozen.value = v }
    const total = computed(() => items.value.length * 2 + hits.value)
    __expose({ resetAll, setState, setMemo, setKey, setFrozen });
    const __returned__ = { props, emit, text, items, hits, state, keyName, keyVal, memoA, frozen, dyn, tone, add, bump, resetAll, setState, setMemo, setKey, setFrozen, total };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", _mergeProps(_guardReactiveProps(_ctx.dyn), { style: _normalizeStyle(_ctx.tone), class: "desk" }), [_createElementVNode("h2", { [_ctx.keyName]: _ctx.keyVal }, _toDisplayString(_ctx.props.title), 17 /* TEXT, FULL_PROPS */), _withDirectives(_createElementVNode("input", { "onUpdate:modelValue": $event => ((_ctx.text) = $event), onKeyup: _withKeys(_ctx.add, ["enter"]), placeholder: "type and press enter" }, null, 8 /* PROPS */, ["onUpdate:modelValue", "onKeyup"]), [[_vModelText, _ctx.text]]), _createElementVNode("button", { onClick: _withModifiers(_ctx.add, ["stop"]) }, "add", 8 /* PROPS */, ["onClick"]), _createElementVNode("button", { onClickOnce: _ctx.bump }, "once", 8 /* PROPS */, ["onClickOnce"]), _createElementVNode("button", { onClick: _ctx.resetAll }, "reset", 8 /* PROPS */, ["onClick"]), _createElementVNode("ul", null, [(_openBlock(true), _createElementBlock(_Fragment, null, _renderList(_ctx.items, (t) => { return (_openBlock(), _createElementBlock("li", null, _toDisplayString(t), 1 /* TEXT */)) }), 256 /* UNKEYED_FRAGMENT */))], -2 /* BAIL */), (_ctx.state == 'idle' ? _createElementVNode("p", null, "state: idle") : (_ctx.state == 'busy' ? _createElementVNode("p", null, "state: busy") : _createElementVNode("span", null, "state: other"))), _cache[0] || (_setBlockTracking(-1), _cache[0] = _createElementVNode("p", null, _toDisplayString(_ctx.frozen), 1 /* TEXT */), _setBlockTracking(1), _cache[0]), _withMemo([_ctx.memoA], () => _createElementVNode("p", null, _toDisplayString(_ctx.total), 1 /* TEXT */), _cache, 1), _createElementVNode("b", null, "hits " + _toDisplayString(_ctx.hits) + " / total " + _toDisplayString(_ctx.total), 1 /* TEXT */)], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
