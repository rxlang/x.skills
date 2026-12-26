<script setup>
const text = defineModel()
</script>

<template>
  <div class="child">
    <span>child got: <strong>{{ text }}</strong></span>
    <button @click="text = text + '!'">bump</button>
    <slot name="extra"><i>child fallback</i></slot>
  </div>
</template>

<style scoped>
.child { border: 1px dashed #30363d; border-radius: 6px; padding: 6px 10px; margin: 6px 0; }
.child button { background: #21262d; color: #c9d1d9; border: 1px solid #30363d;
  border-radius: 6px; padding: 2px 8px; margin-left: 8px; cursor: pointer; }
.child :deep(strong) { color: #ffa657; }
</style>
