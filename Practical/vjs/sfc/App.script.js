export default {
  name: 'App',
  props: {
    title: { type: String, default: 'SFC src imports' }
  },
  data() {
    return {
      locale: 'zh',
      dark: false,
      note: '',
      items: ['script', 'template', 'style', 'custom blocks']
    }
  },
  computed: {
    count() {
      return this.items.length
    }
  },
  methods: {
    toggle() {
      this.dark = !this.dark
    },
    pick(v) {
      this.locale = v
    },
    add() {
      this.items.push(this.note)
      this.note = ''
    }
  }
}
