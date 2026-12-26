# App.vue 说明

这个 SFC 的三段内容全部来自外部文件：

- `<script src="./App.script.js">` → Options API
- `<template src="./App.template.html">` → 模板
- `<style scoped src="./App.theme.css">` → 带 scopeId 的样式

Custom Blocks 由 vjs 拆成同名独立产物，交给工具或页面按需加载，不进编译链。
