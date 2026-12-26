<!--
跟 Vue 说 Hello World！
-->
<script setup>
import { ref } from 'vue'
const message = ref('Hello World!')
</script>
<template>
  <h1>{{ message }}</h1>
</template>
<style scoped>
h1 { color: #42b883; }
</style>
