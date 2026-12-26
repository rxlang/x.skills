<script setup>
const props = defineProps({ title: { type: String, default: 'card' } })
</script>

<template>
  <div class="card">
    <header class="card-head"><slot name="header">{{ title }}</slot></header>
    <section class="card-body"><slot>card fallback</slot></section>
  </div>
</template>

<style scoped>
.card { background: #161b22; border: 1px solid #30363d; border-radius: 8px; padding: 10px; }
.card-head { color: #58a6ff; font-weight: 700; border-bottom: 1px solid #30363d; padding-bottom: 4px; }
.card-body { padding-top: 6px; }
.card :global(.tag) { color: #d2a8ff; }
</style>
