<script setup>
import { ref } from 'vue'
const colors = ref(['#42b883', '#e96900', '#35495e'])
const active = ref(0)
const note = ref('pick one')
const show = ref(true)
function pick(e) {
  const c = e.target.title
  active.value = colors.value.indexOf(c)
  note.value = 'picked ' + c
}
function toggle() { show.value = !show.value }
defineExpose({ pick, toggle })
</script>
<template>
  <div class="palette" :class="active == 0 ? 'first' : 'other'">
    <button @click.prevent="toggle">toggle</button>
    <div v-if="show">
      <span v-for="c in colors" :title="c" @click="pick">{{ c }}</span>
      <p>{{ note }}</p>
    </div>
    <p v-else>hidden</p>
    <b>active {{ active }}</b>
  </div>
</template>
<style scoped>
.palette span { display: inline-block; padding: 4px 8px; margin: 2px; cursor: pointer; }
.palette.first { border-left: 4px solid #42b883; }
.palette.other { border-left: 4px solid #e96900; }
</style>
