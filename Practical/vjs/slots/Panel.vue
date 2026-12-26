<script setup>
import List from './List.vue'
const t = defineModel('title')
const box = { id: 'panel-box', 'data-kind': 'slot-demo' }
</script>

<template>
  <div class="panel" v-bind="box">
    <h3>{{ t }}</h3>
    <button @click="t = t + '!'">bump</button>
    <List :items="['a', 'b', 'c']">
      <template #row="{ item, i }"><em>{{ i }}:{{ item }}</em></template>
      <template #default="{ total }"><small>total {{ total }}</small></template>
    </List>
  </div>
</template>

<style scoped>
.panel { background: #161b22; border: 1px solid #30363d; border-radius: 8px; padding: 10px; }
.panel h3 { color: #58a6ff; margin: 0 0 6px; }
.panel button { background: #21262d; color: #c9d1d9; border: 1px solid #30363d;
  border-radius: 6px; padding: 2px 8px; cursor: pointer; }
</style>
