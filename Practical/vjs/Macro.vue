<script>
import { computed } from 'vue'
export default {
  name: 'MacroCard',
  inheritAttrs: false
}
</script>
<script setup>
const props = defineProps({ label: String, count: { default: 1 } })
const emit = defineEmits(['ping'])
defineOptions({ customOption: true })
const ping = () => emit('ping')
defineExpose({ ping })
const extra = computed(() => props.label + '!')
const attrs = { title: 'from v-bind' }
const cls = 'card'
const sty = { color: '#42b883' }
</script>
<template>
  <div v-bind="attrs" :class="cls" :style="sty">
    <h2>{{ props.label }}</h2>
    <button @click="ping">ping {{ props.count }}</button>
    <span>{{ extra }}</span>
  </div>
</template>
<style scoped>
.card { padding: 8px; }
</style>
