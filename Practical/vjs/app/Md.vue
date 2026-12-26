<script setup>
import { ref, computed } from 'vue'
const raw = ref([
  '# 夜间模式',
  '',
  '这是一个 **粗体** 词和另一个 **加亮** 词。',
  '',
  '## 二级标题',
  '普通段落，支持 **行内强调**。',
  '',
  '## 特性表',
  '| 语法 | 含义 | 状态 |',
  '| --- | :---: | ---: |',
  '| # | 一级标题 | 支持 |',
  '| ## | 二级标题 | 支持 |',
  '| **x** | 粗体 | 支持 |',
  '| 转义 | 表格 | 支持 |',
  '',
  '### 三级标题',
  '改上面的文本框，下面的渲染会跟着变。'
].join('\n'))
const blocks = computed(() => parse(raw.value))
function inline(s) {
  s = s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
  return s.replace(/\*\*([^*]+)\*\*/g, '<strong class="md-b">$1</strong>')
}
function splitRow(line) {
  let t = line.trim()
  if (t.indexOf('|') == 0) t = t.slice(1)
  if (t.lastIndexOf('|') == t.length - 1) t = t.slice(0, -1)
  return t.split('|').map(c => inline(c.trim()))
}
function isSep(line) {
  return line.indexOf('-') >= 0 && /^\s*\|?[\s:\-|]+\|?\s*$/.test(line)
}
function parse(md) {
  const out = []
  const lines = md.split('\n')
  let i = 0
  while (i < lines.length) {
    const t = lines[i].trim()
    if (t == '') { i = i + 1; continue }
    const h = /^(#{1,3})\s+(.*)$/.exec(t)
    if (h) {
      out.push({ type: 'h' + h[1].length, html: inline(h[2]) })
      i = i + 1
      continue
    }
    if (t.indexOf('|') >= 0 && i + 1 < lines.length && isSep(lines[i + 1])) {
      const head = splitRow(t)
      i = i + 2
      const rows = []
      while (i < lines.length && lines[i].trim() != '' && lines[i].indexOf('|') >= 0) {
        rows.push(splitRow(lines[i]))
        i = i + 1
      }
      out.push({ type: 'table', head: head, rows: rows })
      continue
    }
    out.push({ type: 'p', html: inline(t) })
    i = i + 1
  }
  return out
}
</script>
<template>
  <div class="md-wrap">
    <h2>Vue 夜间配色 · 简易 Markdown</h2>
    <textarea v-model="raw"></textarea>
    <div class="md">
      <div class="md-block" v-for="b in blocks">
        <h1 v-if="b.type == 'h1'" v-html="b.html"></h1>
        <h2 v-else-if="b.type == 'h2'" v-html="b.html"></h2>
        <h3 v-else-if="b.type == 'h3'" v-html="b.html"></h3>
        <p v-else-if="b.type == 'p'" v-html="b.html"></p>
        <table v-else-if="b.type == 'table'">
          <thead><tr><th v-for="h in b.head" v-html="h"></th></tr></thead>
          <tbody><tr v-for="r in b.rows"><td v-for="c in r" v-html="c"></td></tr></tbody>
        </table>
        <p v-else>unknown block</p>
      </div>
    </div>
    <b>blocks {{ blocks.length }}</b>
  </div>
</template>
<style scoped>
.md-wrap { max-width: 720px; margin: 0 auto; padding: 16px; }
.md-wrap h2 { color: #58a6ff; font-size: 18px; }
.md-wrap textarea { width: 100%; height: 120px; box-sizing: border-box;
  background: #0d1117; color: #c9d1d9; border: 1px solid #30363d; border-radius: 6px;
  padding: 8px; font-family: monospace; font-size: 12px; }
.md { background: #161b22; border: 1px solid #30363d; border-radius: 6px; padding: 12px; margin-top: 10px; }
.md h1 { color: #79c0ff; font-size: 22px; border-bottom: 1px solid #30363d; padding-bottom: 4px; }
.md h2 { color: #79c0ff; font-size: 18px; }
.md h3 { color: #d2a8ff; font-size: 15px; }
.md p { color: #c9d1d9; line-height: 1.6; margin: 8px 0; }
.md table { border-collapse: collapse; width: 100%; margin: 10px 0; }
.md th { background: #0d1117; color: #58a6ff; border: 1px solid #30363d; padding: 6px 10px; text-align: left; }
.md td { border: 1px solid #30363d; padding: 6px 10px; color: #c9d1d9; }
.md tbody tr:nth-child(even) { background: #1c2128; }
.md-block { margin: 0; }
.md-wrap b { display: block; color: #8b949e; font-size: 12px; margin-top: 8px; }
</style>
<style>
body { background: #0d1117; color: #c9d1d9; font-family: system-ui, sans-serif; margin: 0; }
.md-b { color: #ffa657; font-weight: 700; }
</style>
