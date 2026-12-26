<script setup>
import { ref, computed } from 'vue'
const props = defineProps({ title: String })
const emit = defineEmits(['reset'])
defineOptions({ appKind: 'counter' })
defineExpose({ resetAll, setState, setMemo, setKey, setFrozen })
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
</script>
<template>
  <div class="desk" v-bind="dyn" :style="tone">
    <h2 :[keyName]="keyVal">{{ props.title }}</h2>
    <input v-model="text" @keyup.enter="add" placeholder="type and press enter">
    <button @click.stop="add">add</button>
    <button @click.once="bump">once</button>
    <button @click="resetAll">reset</button>
    <ul><li v-for="t in items">{{ t }}</li></ul>
    <p v-if="state == 'idle'">state: idle</p>
    <p v-else-if="state == 'busy'">state: busy</p>
    <span v-else>state: other</span>
    <p v-once>{{ frozen }}</p>
    <p v-memo="[memoA]">{{ total }}</p>
    <b>hits {{ hits }} / total {{ total }}</b>
  </div>
</template>
<style scoped>
.desk { padding: 8px; border: 1px solid #ddd; }
.desk b { display: block; }
</style>
