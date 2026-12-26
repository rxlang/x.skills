<script>
export default {
  name: 'VueMd',
  props: {
    heading: { type: String, default: '纯 Vue · 夜间 Markdown' }
  },
  data() {
    return {
      theme: 'night',
      raw: [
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
      ].join('\n')
    }
  },
  computed: {
    blocks() {
      return this.parse(this.raw)
    },
    count() {
      return this.blocks.length
    }
  },
  methods: {
    toggleTheme() {
      this.theme = this.theme == 'night' ? 'day' : 'night'
    },
    setTheme(v) {
      this.theme = v
    },
    inline(s) {
      s = s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
      return s.replace(/\*\*([^*]+)\*\*/g, '<strong class="md-b">$1</strong>')
    },
    splitRow(line) {
      let t = line.trim()
      if (t.indexOf('|') == 0) t = t.slice(1)
      if (t.lastIndexOf('|') == t.length - 1) t = t.slice(0, -1)
      return t.split('|').map(c => this.inline(c.trim()))
    },
    isSep(line) {
      return line.indexOf('-') >= 0 && /^\s*\|?[\s:\-|]+\|?\s*$/.test(line)
    },
    parse(md) {
      const out = []
      const lines = md.split('\n')
      let i = 0
      while (i < lines.length) {
        const t = lines[i].trim()
        if (t == '') { i = i + 1; continue }
        const h = /^(#{1,3})\s+(.*)$/.exec(t)
        if (h) {
          out.push({ type: 'h' + h[1].length, html: this.inline(h[2]) })
          i = i + 1
          continue
        }
        if (t.indexOf('|') >= 0 && i + 1 < lines.length && this.isSep(lines[i + 1])) {
          const head = this.splitRow(t)
          i = i + 2
          const rows = []
          while (i < lines.length && lines[i].trim() != '' && lines[i].indexOf('|') >= 0) {
            rows.push(this.splitRow(lines[i]))
            i = i + 1
          }
          out.push({ type: 'table', head: head, rows: rows })
          continue
        }
        out.push({ type: 'p', html: this.inline(t) })
        i = i + 1
      }
      return out
    }
  }
}
</script>

<template>
  <div class="wrap" :class="{ day: theme == 'day' }">
    <h2 class="bar">{{ heading }}</h2>
    <div class="tools">
      <button @click="toggleTheme">切换主题</button>
      <button @click="setTheme('night')">夜间</button>
      <button @click="setTheme('day')">日间</button>
      <span class="hint">{{ theme == 'night' ? '夜间' : '日间' }}</span>
    </div>
    <textarea v-model="raw"></textarea>
    <div class="md" v-show="count > 0">
      <div class="blk" v-for="(b, bi) in blocks" :key="bi">
        <h1 v-if="b.type == 'h1'" v-html="b.html"></h1>
        <h2 v-else-if="b.type == 'h2'" v-html="b.html"></h2>
        <h3 v-else-if="b.type == 'h3'" v-html="b.html"></h3>
        <p v-else-if="b.type == 'p'" v-html="b.html"></p>
        <table v-else-if="b.type == 'table'">
          <thead><tr><th v-for="(h, hi) in b.head" :key="hi" v-html="h"></th></tr></thead>
          <tbody><tr v-for="(r, ri) in b.rows" :key="ri"><td v-for="(c, ci) in r" :key="ci" v-html="c"></td></tr></tbody>
        </table>
        <p v-else>unknown block</p>
      </div>
    </div>
    <b>{{ count }} blocks · {{ theme }}</b>
  </div>
</template>

<style scoped>
.wrap { max-width: 720px; margin: 0 auto; padding: 16px; }
.bar { color: #58a6ff; font-size: 18px; margin: 0 0 8px; }
.tools { margin-bottom: 8px; }
.tools button { background: #21262d; color: #c9d1d9; border: 1px solid #30363d;
  border-radius: 6px; padding: 4px 10px; margin-right: 4px; cursor: pointer; }
.hint { color: #8b949e; font-size: 12px; margin-left: 6px; }
textarea { width: 100%; height: 110px; box-sizing: border-box;
  background: var(--bg); color: var(--fg); border: 1px solid var(--line);
  border-radius: 6px; padding: 8px; font-family: monospace; font-size: 12px; }
.md { background: var(--card); border: 1px solid var(--line); border-radius: 6px; padding: 12px; margin-top: 10px; }
.md h1 { color: #79c0ff; font-size: 22px; border-bottom: 1px solid var(--line); padding-bottom: 4px; }
.md h2 { color: #79c0ff; font-size: 18px; }
.md h3 { color: #d2a8ff; font-size: 15px; }
.md p { color: var(--fg); line-height: 1.6; margin: 8px 0; }
.md table { border-collapse: collapse; width: 100%; margin: 10px 0; }
.md th { background: var(--bg); color: #58a6ff; border: 1px solid var(--line); padding: 6px 10px; text-align: left; }
.md td { border: 1px solid var(--line); padding: 6px 10px; color: var(--fg); }
.md tbody tr:nth-child(even) { background: #1c2128; }
.wrap b { display: block; color: #8b949e; font-size: 12px; margin-top: 8px; }
.day .bar { color: #0969da; }
.day .md { background: #ffffff; }
</style>

<style>
:root { --bg: #0d1117; --card: #161b22; --fg: #c9d1d9; --line: #30363d; }
body { background: var(--bg); color: var(--fg); font-family: system-ui, sans-serif; margin: 0; }
.md-b { color: #ffa657; font-weight: 700; }
</style>
