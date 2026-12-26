<script setup>
const props = defineProps({ items: { type: Array, default: () => [] } })
</script>

<template>
  <ul class="list">
    <li v-for="(it, idx) in items" :key="idx">
      <slot name="row" :item="it" :i="idx"><b class="fb">fallback {{ idx }}</b></slot>
    </li>
    <slot :total="items.length"><i class="fb">no total</i></slot>
  </ul>
</template>

<style scoped>
.list { list-style: none; padding: 0; margin: 6px 0; }
.list li { padding: 3px 0; color: #c9d1d9; }
.list :deep(em) { color: #79c0ff; font-style: normal; }
.list :deep(small) { color: #8b949e; }
.list .fb { color: #f85149; }
</style>
