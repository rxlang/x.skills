<script setup>
import { ref } from 'vue'
const state = ref('a')
const key = ref('title')
const val = ref('dynamic')
const frozen = ref('once')
const memoA = ref(1)
const memoMsg = ref('memo')
const hits = ref(0)
function bump() { hits.value = hits.value + 1 }
function onEnter() { hits.value = hits.value + 10 }
</script>
<template>
  <div class="branch">
    <p v-if="state == 'a'">A</p>
    <p v-else-if="state == 'b'">B</p>
    <span v-else>OTHER</span>
    <button @click.once="bump">once</button>
    <input @keyup.enter="onEnter">
    <p :[key]="val">dynamic</p>
    <p v-once>{{ frozen }}</p>
    <p v-memo="[memoA]">{{ memoMsg }}</p>
    <b>hits {{ hits }}</b>
  </div>
</template>
<style scoped>
.branch { color: #42b883; }
</style>
<style>
.branch b { font-weight: 700; }
</style>
