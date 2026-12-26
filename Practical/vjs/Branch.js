import { openBlock as _openBlock, createElementBlock as _createElementBlock, createElementVNode as _createElementVNode, toDisplayString as _toDisplayString, withKeys as _withKeys, setBlockTracking as _setBlockTracking, withMemo as _withMemo, defineComponent as _defineComponent } from "vue"
import { ref } from 'vue'

const __sfc__ = _defineComponent({
  __name: "Branch",
  __scopeId: "data-v-153e0495",
  setup(__props, { expose: __expose }) {
    const state = ref('a')
    const key = ref('title')
    const val = ref('dynamic')
    const frozen = ref('once')
    const memoA = ref(1)
    const memoMsg = ref('memo')
    const hits = ref(0)
    function bump() { hits.value = hits.value + 1 }
    function onEnter() { hits.value = hits.value + 10 }
    __expose();
    const __returned__ = { state, key, val, frozen, memoA, memoMsg, hits, bump, onEnter };
    return __returned__;
  }
});

function render(_ctx, _cache) {
  return (_openBlock(), _createElementBlock("div", { class: "branch" }, [(_ctx.state == 'a' ? _createElementVNode("p", null, "A") : (_ctx.state == 'b' ? _createElementVNode("p", null, "B") : _createElementVNode("span", null, "OTHER"))), _createElementVNode("button", { onClickOnce: _ctx.bump }, "once", 8 /* PROPS */, ["onClickOnce"]), _createElementVNode("input", { onKeyup: _withKeys(_ctx.onEnter, ["enter"]) }, null, 8 /* PROPS */, ["onKeyup"]), _createElementVNode("p", { [_ctx.key]: _ctx.val }, "dynamic", 16 /* FULL_PROPS */), _cache[0] || (_setBlockTracking(-1), _cache[0] = _createElementVNode("p", null, _toDisplayString(_ctx.frozen), 1 /* TEXT */), _setBlockTracking(1), _cache[0]), _withMemo([_ctx.memoA], () => _createElementVNode("p", null, _toDisplayString(_ctx.memoMsg), 1 /* TEXT */), _cache, 1), _createElementVNode("b", null, "hits " + _toDisplayString(_ctx.hits), 1 /* TEXT */)], -2 /* BAIL */))
}
__sfc__.render = render;
export default __sfc__;
