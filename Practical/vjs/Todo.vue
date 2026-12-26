<script setup>
import { ref } from 'vue'
const items = ref(['alpha', 'beta'])
const text = ref('')
const ok = ref(true)
function add() { items.value.push(text.value) }
</script>
<template>
  <div class="todo">
    <input v-model="text" @click="add">
    <ul>
      <li v-for="item in items">{{ item }}</li>
    </ul>
    <p v-if="ok">ready</p>
  </div>
</template>
<style scoped>
.todo { color: #333; }
li, .todo p { margin: 0; }
</style>
