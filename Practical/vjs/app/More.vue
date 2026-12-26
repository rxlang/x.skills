<script>
export default {
  name: 'More',
  data() {
    return {
      ok: true,
      items: ['aa', 'bb'],
      flag: false,
      pick: 'a',
      kind: 'text',
      val: '',
      msg: '  hello  ',
      v: 'X',
      k: 'hoverbox',
      hits: 0,
      over: 0
    }
  },
  computed: {
    hs() {
      return { mouseover: this.onOver, mouseout: this.onOut }
    }
  },
  methods: {
    onOver() { this.over = this.over + 1 },
    onOut() { this.over = this.over + 10 },
    bump() { this.hits = this.hits + 1 },
    flip() { this.ok = !this.ok },
    swap() { this.kind = this.kind == 'text' ? 'checkbox' : 'text' }
  }
}
</script>
<template>
  <div class="more">
    <button id="flip" @click="flip">flip</button>
    <template v-if="ok">
      <p class="a">A1</p>
      <p class="a">A2</p>
    </template>
    <template v-else>
      <p class="b">B1</p>
    </template>
    <ul id="list">
      <template v-for="(x, i) in items" :key="i">
        <li>{{ x }}</li>
        <li>{{ i }}</li>
      </template>
    </ul>
    <label><input id="cb" type="checkbox" v-model="flag"> flag {{ flag }}</label>
    <label><input type="radio" v-model="pick" value="a"> a</label>
    <label><input type="radio" v-model="pick" value="b"> b</label>
    <select id="sel" v-model="pick"><option value="a">A</option><option value="b">B</option></select>
    <p id="pick">pick {{ pick }}</p>
    <button id="swap" @click="swap">swap</button>
    <input id="dyn" :type="kind" v-model="val">
    <p id="val">val {{ val }}</p>
    <textarea id="ta" v-model.lazy.trim="msg"></textarea>
    <p id="msg">msg {{ msg }}</p>
    <div id="hoverbox" :data-foo-bar.camel="v" :value.prop="v" :title.attr="v" v-on="hs">over {{ over }}</div>
    <button id="once" @click.capture.once="bump">once</button>
    <p id="hits">hits {{ hits }}</p>
  </div>
</template>
<style scoped>
.more { color: #d2a8ff; }
.more p { margin: 2px 0; }
.more ul { padding-left: 18px; }
</style>
