<script setup>
import { ref } from 'vue'
import Child from './Child.vue'
import Card from './Card.vue'
const msg = ref('hello')
const num = ref(0)
const which = ref('Child')
const list = ref({ a: 1, b: 2 })
const shown = ref(true)
</script>

<template>
  <div class="app">
    <h2>{{ which }} / {{ msg }}</h2>

    <Card title="graph demo">
      <template #header><b class="tag">slot: {{ which }}</b></template>
      <Child v-model="msg">
        <template #extra><em>from parent slot</em></template>
      </Child>
    </Card>

    <div class="row">
      <input v-model.trim="msg" placeholder="trim">
      <input v-model.number="num" type="number">
      <input v-model.lazy="msg">
    </div>

    <button @click="which = which == 'Child' ? 'Card' : 'Child'">switch</button>
    <button @click="shown = !shown">toggle show</button>
    <component :is="which" v-show="shown" title="dynamic" />

    <ul>
      <li v-for="(v, k, i) of list" :key="k">{{ i }}:{{ k }}={{ v }}</li>
    </ul>
    <p v-text="msg"></p>
    <b>{{ num }} / {{ msg }} / {{ shown }}</b>
  </div>
</template>

<style scoped>
.app { max-width: 680px; margin: 0 auto; padding: 14px; }
.app h2 { color: #58a6ff; font-size: 18px; }
.row { margin: 8px 0; }
.row input { background: #0d1117; color: #c9d1d9; border: 1px solid #30363d;
  border-radius: 6px; padding: 3px 6px; margin-right: 4px; }
.app button { background: #21262d; color: #c9d1d9; border: 1px solid #30363d;
  border-radius: 6px; padding: 3px 8px; margin-right: 4px; cursor: pointer; }
.app ul { color: #c9d1d9; }
.app li { padding: 2px 0; }
.app p { color: #8b949e; }
.app > b { display: block; color: #ffa657; margin-top: 8px; }
.app :deep(.child span) { color: #79c0ff; }
</style>

<style>
body { background: #0d1117; color: #c9d1d9; font-family: system-ui, sans-serif; margin: 0; }
</style>
