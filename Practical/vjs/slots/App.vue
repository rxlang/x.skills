<script setup>
import { ref } from 'vue'
import Panel from './Panel.vue'
const title = ref('hello')
</script>

<template>
  <div class="app">
    <Panel v-model:title="title" />
    <p>parent: {{ title }}</p>
  </div>
</template>

<style scoped>
.app { max-width: 640px; margin: 0 auto; padding: 14px; }
.app p { color: #ffa657; }
</style>

<style>
body { background: #0d1117; color: #c9d1d9; font-family: system-ui, sans-serif; margin: 0; }
</style>
