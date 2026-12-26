# vjs demo

`.vue -> .js` 一对一编译器，纯 x-lang 写，独立项目，不认识 qjsweb。

## 模块拆分

入口在 `src/`，x-lang 的 import 从入口同目录解析，平铺模块名，无点路径、无打包。

| 模块 | 职责 |
|---|---|
| `src/vjscc.x` | 一次性进程入口：`--info` / `--out=` / 扫 `*.vue`；入口模块内定义 concept |
| `src/vjs_api.x` | 门面：`compile_sfc` / `compile_all(*, verbose=)` / `discover` / `info` |
| `src/vjs_util.x` | I/O、原子写、转义 / 缩进等组合逻辑、诊断 `VjsError`；`str.join` / `str.startswith` / `str.splitlines` 一律直接用语言自带 |
| `src/vjs_meta.x` | Vue 3 协议常量：`constexpr` / `type Flag = int` / helper 名表 / PatchFlags 注释 |
| `src/vjs_reflect.x` | **反射驱动的指令注册表**：`DirectiveTable` 的 `on_<name>` 方法由 `dir()` 自动发现，`getattr()` 动态分派 |
| `src/vjs_mods.x` | **第二张反射注册表**：`ModifierTable` 的 `mod_<name>` 由 `dir()` 发现，翻译事件/按键修饰符 |
| `src/vjs_macro.x` | **第三张反射注册表**：`MacroTable` 的 `mac_<name>` 由 `dir()` 发现，把 `defineProps` 等编译期宏展开成 `__sfc__` 字段 / setup 绑定 |
| `src/vjs_mount.x` | **第四张反射注册表**：`MountTable` 的 `mount_<Name>` 由 `dir()` 发现，给自动生成的 index.html 提供挂载 props |
| `src/vjs_html.x` | **第五张反射表 + 自动产出**：`SectionTable` 的 `sec_<NN>_<name>` 由 `dir()` 发现并按名字序号定序，拼出 index.html；顺带把 runtime 标准件带到 `--out=` 目录 |
| `src/vjs_sfc.x` | 段切分、普通 `<script>` 分析、`<script setup>` 宏展开、`hashlib` 出 `data-v-*` |
| `src/vjs_template.x` | 栈式 HTML 解析 -> dict 节点 -> `match/case` 分派 -> Vue 3 render 串 |
| `src/vjs_style.x` | scoped CSS，复合选择器逐段挂 `[data-v-*]` |
| `src/vjs_emit.x` | ESM 产物组装（`_defineComponent` / `__default__` / 宏字段 / `setup` / `render`） |
| `src/vjs_concepts.x` | 运行时结构化约束的模块导出面（`DirectiveHandler` / `MacroHandler` / `Flag`） |
| `src/vjs_selftest.x` | 编译器自身回归 |

## 用上的 x-lang 高级特性

- **反射**：五张表都由 `dir()` 自动发现 + `getattr()` 动态分派 + `hasattr()` 判可用 + `fn.__name__` 自描述；新增一条指令只需在 `DirectiveTable` 加 `on_<name>`、一个修饰符加 `mod_<name>`、一个 `defineXxx` 宏加 `mac_<name>`、一个挂载 props 加 `mount_<Name>`、一段 HTML 加 `sec_<NN>_<name>`。五张表都没有第二份清单、没有 if-elif 链
- **自描述**：selftest 用 `__methods__` / `__ops__` / `dir()` 三通道验"普通类无 concept 方法集、任意类有运算自描述"
- **concept / 结构化类型**：`DirectiveHandler` / `MacroHandler` 要求 `describe`，`instanceof` 运行时校验，`.__methods__` 自描述
- **类型面**：`type Flag = int`、`constexpr PATCH_TEXT = 1`、注解/泛型面已在语言侧验过
- **控制流**：`match/case`（节点与结果 dict 模式）、`switch/case`（历史形态）、`defer`（退出 `v-for` 作用域时弹出局部变量，selftest 专门验不泄漏）、`while` 索引遍历做相邻兄弟合并
- **语法面**：参数属性 `private table`、类文档字符串、f-string/三引号、`rf"..."` 类字面量、推导式、仅关键字参数 `compile_all(*, verbose=)`、自定义异常 `VjsError`、`try/except` 诊断
- **标准库**：`re`（三段/插值/指令/宏）、`hashlib.sha256`（scopeId）、`os.path` 命名空间、`sourcemap`（Source Map v3 生成）、`json`、`open`/`with`、`sys.argv`
- **收口层落地**：`re` 偏移与字符串切片同为码点语义，`<template>` 深度配对直接按 `match.start()/end()` 切片（不再用 ASCII 标记绕）；`os.path.join` 等命名空间替代扁平别名；concept 定义在 `vjs_concepts.x` 并由 `dir(mod)` / `getattr(mod, ...)` 取用
- **语法层落地**：`??` 与 `?[` 替换 `"x" in d` 防御链，`{**d}` / `case **rest` 纳入编译器自身回归断言
- **能力层落地**：`--sourcemap` 用语言自带 `sourcemap` 模块产 v3 map（含 `sourcesContent` 与 VLQ 映射），关掉开关后旧 map 由模块图账本自动回收

## 跑

```sh
xen vjs                      # 扫当前目录所有 *.vue（x.json scripts，面向 x 脚本）
xen vjs --info               # 打印三张反射表、concept 方法集、helper 协议表
xen vjs --out=www            # 产物落到指定目录，index.html 与 runtime 标准件自动带过去
xen vjs --no-index           # 只出 .js/.css，不碰 index.html
xen vjs --force-index        # 无条件覆盖 index.html（用于接管手写文件）
xen vjs --dir=app            # 从 app/ 读 .vue，就地产出（index + runtime 自动带过去）
xen vjs --in=app --out=www   # 从 app/ 读，全部产物落 www/
xen vjs app --out=www        # 目录也可直接当位置参数
xen vjs --dir=app app/Palette.vue  # 显式列出 .vue 时优先，不扫目录
xen vjs --sourcemap           # 额外产出 <Name>.js.map（Source Map v3）+ sourceMappingURL
xen run src/vjscc.x Todo.vue # 只编一个
xen selftest                 # 编译器自身回归
```

产物落当前目录，供静态服务（如 qjsweb 的 `www/`）使用。两边唯一的接口是磁盘上多了几个 `.js`/`.css`。

`vue.runtime.esm-browser.js` 是**预置标准件**，已随项目附带：Vue 3.5.48 官方 `dist/vue.runtime.esm-browser.prod.js`（117 KB，MIT），从公共 CDN 取来改名即用。它只是浏览器自己加载的一个独立 ESM 文件 —— 不进编译链、不打包、不整合、不碰 nodejs/npm。importmap 指向它，编译器不进浏览器。

`vjs_meta.HELPERS` 里的 20 个 helper 名逐一核对过，全部是该 runtime 的真实导出名 —— 协议暗号不是照文档猜的。

## 真的跑起来

ESM + importmap 必须走 HTTP（`file://` 会被 CORS 挡），任意静态服务都行，不需要 nodejs：

```sh
cd vjs-demo
python3 -m http.server 8931
# 浏览器打开 http://127.0.0.1:8931/index.html
```

`index.html` 与产物用相对路径，整个目录放到任意静态根（含 qjsweb 的 `www/`）都可直接服务；两边唯一的接口仍是"磁盘上多了几个文件"。`index.html` 现在由 `xen vjs` 自动产出，用 `--out=` 时 `index.html` 和 `vue.runtime.esm-browser.js` 都会自动落到目标目录，不用手动搬。

实机（headless Chromium）验证过：五个组件全部挂载，`scopeId` 逐个挂对；点按钮 `clicked 0 -> 1`、`v-model` 输入后 `v-for` 新增一项。第三刀做了 `v-if` 链 `A -> B -> OTHER` 切换、`v-once` 不更新、`v-memo` 只在依赖变化时更新、动态参数名、`@click.once` 点两次只 +1、`@keyup.enter` 命中 +10。第四刀的 `Macro.vue` 另做了一轮交互：`v-bind="attrs"` 的 `title`、`:class`/`:style` 归一化、props/computed 渲染、`defineExpose` 暴露的 `ping`、点击后 `defineEmits` 的 `emit('ping')` 计数、普通 `<script>` 的 `name` 与 `inheritAttrs: false`、`defineOptions` 自定义字段 —— 全部通过，控制台零错误。第五刀另验了自动生成的 index.html 在浏览器里五个挂载点全部渲染，`--out=_www` 生成的目录单独起静态服务同样跑通。第六刀对 `app/` 两个小应用另做了一轮 25 项交互断言（headless Chromium）：props / 动态参数名 / `v-bind` 对象 / `:style` / `v-for` / `v-if` 链 / `defineOptions` / expose 的初始渲染全对；`v-model` 输入 + 回车新增一项、`@click.stop` 新增、`@click.once` 点两次只 +1、state 链切到 busy/other、`v-once` 改值不更新、`v-memo` 依赖变才更新、动态参数名换 key、`reset` 清空并触发 emit、调色板选色与 toggle 显隐 —— **25/25 全 OK，控制台零错误**。目录输入另验了就地/异地输出、显式文件优先、增删组件自动跟随、手写保护与 force、JIT 三模式产物逐字节一致、TS 拒绝 rc=1、零 `.tmp` 残留。第七刀对 `Md.vue` 另做 26 项浏览器断言：夜间配色逐项核对 computed 颜色（body `#0d1117`、卡片 `#161b22`、边框 `#30363d`、h1 `#79c0ff`、h3 `#d2a8ff`、粗体 `#ffa657`、表头 `#58a6ff`、斑马纹 `#1c2128`、textarea 暗底）；`#`/`##`/`###` 各级标题、`**粗体**` 转 `<strong class="md-b">`（全局样式生效）、表头 3 列 / 4 行数据 / 单元格内粗体 / 表格边框；以及改 textarea 后 `computed` 重解析出新的标题、表格和块数 —— **26/26 全 OK，控制台零错误**。

## 自动 index.html

`xen vjs` 编译完顺手把入口页也写了：生成器只吃本次 `compile_all` 的返回列表（哪些 `.js`、哪些 `.css`、组件名），不扫目录猜组件、不维护跨文件图。

- importmap 指向 `./vue.runtime.esm-browser.js`，且排在第一个 module script 之前
- 只为有 CSS 的组件生成 `<link>`；每个组件一个 `<div id="<lower(name)>">`
- `<script type="module">` 里按顺序 `import X from './X.js'`，再 `createApp(X).mount('#x')`
- 挂载 props 走第四张反射表 `mount_<Name>`：本 demo 给 `Macro` 配了 `{ label: "hello", count: 2 }`，其余组件不传
- HTML 结构走第五张反射表 `sec_<NN>_<name>`，六段按名字序号定序拼接，`--info` 会打印出来
- 写文件仍走 `write_atomic`（`.tmp` + rename）

**手写保护**：产物带 `<!-- vjs:generated -->` 标记；已存在的 index.html 不含该标记时默认拒绝覆盖并提示 `--force-index`，避免吃掉手改的入口页。`--no-index` 可完全跳过这一步。

**增删组件自动跟随**：新增 `Temp.vue` 后重跑，index.html 自动多出 `<div id="temp">` / `import Temp` / `createApp(Temp)`；删掉 `.vue` 再跑，对应行自动回收，文件逐字复原。这就是"自动处理产出"和"维护一份前端清单"的区别：清单由编译结果生成，不是另一份需要同步的真相源。

`--out=www` 时若目标目录没有 runtime 标准件，会把项目根的 `vue.runtime.esm-browser.js` 拷过去（不打包、不整合，只是拷贝一个预置文件），所以 `www/` 可以直接当静态根起服务。

## 从目录输入

`--dir=<path>` / `--in=<path>`，或直接把目录当位置参数。语义很简单：

| | 行为 |
|---|---|
| 输入 | `discover(dir)` = 该目录下排序后的 `*.vue`，非递归 |
| 输出 | 未给 `--out=` 时**就地**产出到输入目录；给了就全部落目标目录（含 `index.html` 与 runtime 标准件） |
| 优先级 | 显式列出的 `.vue` 文件 > 目录扫描 |
| 不变 | 仍是"改完跑一次、浏览器 F5"，不建输入目录的模块图，不记录谁依赖谁 |

`--no-index` / `--force-index` / 手写标记保护对目录输入同样生效。增删目录里的 `.vue` 后重跑，index.html 的挂载点与 import 行自动跟随，没有第二份前端清单要同步。

## app/ 小应用与 www/ 产物

`app/` 里放了几个**真能玩**的 Vue 小应用，专门用来压编译器的综合能力：

- **`Counter.vue`** 计分台：`defineProps` / `defineEmits` / `defineOptions` / `defineExpose`、`v-bind="obj"`、`:style` 归一化、`:[key]` 动态参数名、`v-model` + `@keyup.enter`、`@click.stop` / `@click.once`、`v-for`、`v-if` / `v-else-if` / `v-else` 链、`v-once`、`v-memo`、computed
- **`Palette.vue`** 调色板：`v-for` 局部变量用于 `:title` 与插值、静态 `class` + `:class` 归一化、`@click.prevent`、`v-if` 切换、expose 驱动
- **`Md.vue`** 夜间配色 + 简易 Markdown 解析器：解析 `#`/`##`/`###` 标题、`**粗体**`、管道表格（含对齐分隔行、单元格内粗体），输出成块数组后由 `v-for` + `v-if` 链分派、`v-html` 落地；`textarea` 用 `v-model` 绑原文，`computed` 实时重解析。夜间配色是 GitHub Dark 风格的 scoped 段，另配一个全局 `<style>` 段给 `v-html` 内部生成的 `<strong class="md-b">` 上色（innerHTML 里的元素不带 scopeId，这正是 scoped + 全局两段并存的意义）。解析器本身是 `<script setup>` 里的纯 JS，vjs 不解析 JS、原样搬运

- **`More.vue`** 更多语法验收集：`<template v-if>` / `v-else` / `<template v-for :key>`、五种原生 `v-model` 控件指令、`.camel` / `.prop` / `.attr`、无参 `v-on="obj"`、`@click.capture.once`，以及 `v-model.lazy.trim`

`www/` 是 `xen vjs --in=app --out=www` 的现成产物：四个 `.js` + 四个 `.css` + 自动生成的 `index.html` + 自动带过去的 `vue.runtime.esm-browser.js`，可直接当静态根起服务。

## vuemd/ — 纯 Vue 版

`app/Md.vue` 是 `<script setup>` 的编译器压测件；`vuemd/VueMd.vue` 是**按标准 Vue SFC 习惯写的另一版**：普通 `<script>` + Options API（`props` / `data` / `computed` / `methods`），模板用 `v-for="(b, bi) in blocks" :key="bi"`、`:class="{ day: theme == 'day' }"`、`@click="setTheme('day')"`、`v-show="count > 0"`、三元插值，样式用 `:root` CSS 变量 + scoped 段。不为迁就 vjs 改写法，缺的能力在编译器侧补齐。

```sh
xen vjs --dir=vuemd        # 就地产出 VueMd.js / VueMd.css / index.html / runtime
python3 -m http.server 8934 --directory vuemd
```

写这一版时 vjs 补了六处（都是"编译能过但产物不可用"或"直接拒载"级的）：

| 缺口 | 补法 |
|---|---|
| 只有普通 `<script>` 时 `缺 <script setup>` 直接拒载 | `parse` 允许无 setup；`emit` 只在有 setup 时注入 `setup()` 块，普通 SFC 走 `...__default__` + `__name` + render |
| `v-for="(b, bi) in blocks"` 只认 `item in items` | `on_for` 拆左侧为 `locals` 名单，回调签名 `(b, bi)`，全部变量进作用域链；`:key="bi"` 自动命中；`key` 不进 `dynamicProps` |
| `:class="{ day: ... }"` / `count > 0` / 三元插值被拼成 `_ctx.{...}` | `prefix_expr` 词法扫描：裸标识符挂 `_ctx.`，字符串/关键字/属性名/对象键/local 不动 |
| **属性值里含 `>` 时标签被截断**（`v-show="count > 0"` 变成残缺属性 + 文本 `0">`） | tokenizer 与 open-tag 正则改引号感知，引号内的 `>` 不截断 |
| `@click="setTheme('day')"` 直接当函数值，点击会炸 | 非简单标识符的事件值包成 `() => ...`，简单名仍是函数引用 |
| 空 `setup()` 返回 `__returned__ = {}` 干扰 Options API | 无 setup 时根本不生成 setup 段 |

## sfc/ — SFC src imports 与 Custom Blocks

按 Vue SFC 规范写的又一版，专门压"内容不在 `.vue` 里"的形态：

```vue
<script src="./App.script.js"></script>
<template src="./App.template.html"></template>
<style scoped src="./App.theme.css"></style>

<docs src="./App.docs.md"></docs>
<i18n lang="json">{"zh": {...}, "en": {...}}</i18n>
<route src="./App.route.json"/>
```

```sh
xen vjs --info sfc/App.vue   # 打印 descriptor：段来源、styles、custom blocks 与产物名
xen vjs --dir=sfc            # 就地产出
xen vjs --dir=sfc --out=www2 # 全部产物（含 custom）落异地
```

**src imports**：`src` 相对 `.vue` 所在目录解析，四段都支持；内联内容与 `src=` 互斥（官方规则，违反即带诊断拒载）；`lang=` 非 js/html/css 明确拒绝。因为 vjs 每次都是全量重读，改外部文件后重跑一次 `xen vjs` 即可，**不建依赖图、不做失效传播**。

**Custom Blocks**：非 `script`/`template`/`style` 的顶层块一律登记为 custom（闭合 / 自闭合 / 内联 / `src=` 四种形态都认），内容原样拆成 `<name>.<tag>.<ext>` 独立产物，扩展名由 `lang` 或 `src` 后缀决定。它们**不进编译链、不被 index.html 引用**——按 Vue 官方语义交给工具/页面按需加载。就地输出时产物可能与 `src` 输入同名，此时源文件本身就是产物，编译器绝不覆盖它（selftest 连跑三次验证 md5 不变）。

第九刀为此补的：`vjs_sfc.parse` 从"正则取第一个段"改成完整块扫描（先摘三大块，再在剩余顶层文本里认 custom，避免模板内部标签被误判）；`describe()` + `--info <file.vue>` 报告 descriptor；`compile_sfc` 落地 custom 产物并做同名保护。

## graph/ — 更多 Vue 特性与轻量模块图

三个组件组成一条依赖链：`Parent.vue` 里 `import Child from './Child.vue'` / `import Card from './Card.vue'`，并被 `defineModel`、具名插槽（`#header` / `#extra`）、`<component :is>`、`v-model.trim/.number/.lazy`、`v-for="(v,k,i) of obj"`、`v-text`、`:deep()` / `:global()` 一起压着。

```sh
xen vjs --dir=graph --graph-info   # 打印边、拓扑序、摘要、本次待编译数
xen vjs --dir=graph               # 增量编译
xen vjs --dir=graph --force       # 全量重编
xen vjs --no-graph                # 退回不建图的老行为
```

**轻量模块图**（`src/vjs_graph.x`，第十刀新增，输出目录里一份 `.vjs-graph.json`）：
- 从根 `.vue` 出发 BFS 收 `import X from './X.vue'` 边，拓扑排序保证依赖先编；循环依赖带诊断拒载
- 摘要 = `.vue` 自身内容 + 所有外链 `src` 文件内容的 sha256，改外部文件也会被看见
- 摘要或依赖变了就重编，并**沿依赖边向下游传播**（改 `Child.vue` 会连带重编 `Parent.vue`）
- 账本记产物清单，删掉 `.vue` 后旧 `.js/.css/custom` 自动回收；账本只存文件名，不绑输出目录
- 被别的组件 import 的 `.vue` 不再单独挂载；`index.html` 仍挂根节点，但 CSS link 覆盖全部组件
- `.vue` import 说明符按图改写成 `.js`，并注入 `components: { ... }` 让 `_resolveDynamicComponent` 能按名字解析
- `--graph-info` 现在在编译后打印，每个节点带 `*` 标本次重编、下一行列出产物清单
- BFS 支持跨目录 `import X from './sub/X.vue'`；循环依赖与"不同目录同名组件（产物会互相覆盖）"都带诊断拒载
- 账本只存文件名不绑输出目录，所以 `--out=` 到任意目录时三种 JIT 模式的 `.vjs-graph.json` 也逐字节一致

**更多 Vue 特性**（编译器侧补齐，helper 全部对过 runtime 真实导出）：
| 能力 | 产物 |
|---|---|
| `defineModel()` | `useModel(__props, ...)` + `props`/`emits` + 自动 import，第 5 个宏 |
| 具名/默认/回退插槽 | `_renderSlot` + `_withCtx`，`<template #name>` 按深度配对，不再误判成 custom 块 |
| 组件 import | `_createVNode` + `components` 注册；组件 `v-model` → `modelValue` + `onUpdate:modelValue` |
| `<component :is>` | `_resolveDynamicComponent`，`:is` 不透传，可叠 `v-show` |
| `v-model` 修饰符 | 官方 directive 第 4 项 `{ "trim": true }` 等，不是数组 |
| `v-for ... of ...` 三变量 | 回调 `(v, k, i)` + `:key` |
| `v-text` / `v-pre` / `v-cloak` | `textContent` / 忽略 |
| `:deep()` / `:global()` / `:slotted()` | 括号内空格保护、组合符 `>` 不挂 scopeId |

## slots/ — 作用域插槽与自定义 v-model 参数

三层组件链 `App.vue → Panel.vue → List.vue`，专压"插槽内容归谁"和"模型参数不叫 modelValue"：

```vue
<!-- List.vue：提供作用域 props + fallback -->
<li v-for="(it, idx) in items" :key="idx">
  <slot name="row" :item="it" :i="idx"><b>fallback {{ idx }}</b></slot>
</li>
<slot :total="items.length"><i>no total</i></slot>

<!-- Panel.vue：解构消费 + 具名 defineModel + 无参 v-bind -->
const t = defineModel('title')
<List :items="['a','b','c']">
  <template #row="{ item, i }"><em>{{ i }}:{{ item }}</em></template>
  <template #default="{ total }"><small>total {{ total }}</small></template>
</List>

<!-- App.vue -->
<Panel v-model:title="title" />
```

```sh
xen vjs --dir=slots --graph-info
```

产物形状全部对齐官方协议：
- `_renderSlot(_ctx.$slots, "row", { item: it, i: idx }, () => [...])` —— props 是第 3 参数、fallback 是第 4 参数
- `_withCtx(({ item, i }) => [...])` —— 解构形参进 `ctx["locals"]`，`scope_expr` 不挂 `_ctx.`；用 `defer` 保证形参 local 在函数退出时 LIFO 弹出，多个具名插槽互不串味
- `defineModel('title')` → `_useModel(__props, "title")` + `props: { "title": {} }` + `emits: ["update:title"]` + 自动 import
- `v-model:title` → `title: _ctx.title` + `"onUpdate:title"`，不是 `modelValue`；元素上写 `v-model:xxx` 明确拒载
- 组件/元素上无参 `v-bind` 走 `_mergeProps(_guardReactiveProps(...), {...})`

**一个语义注脚**：`<slot>` 的插槽内容归**消费方**作用域，所以 `List.vue` 里给插槽内的 `<em>` 上色不能用普通 scoped 选择器，得写 `.list :deep(em)`；这也顺手验了第十刀的 `:deep` 括号内处理。实机 16 项断言全 OK，控制台零错误。

## 三不 + 轻量模块图

- 不整合：每个 `.vue` 独立编译，产物 `<name>.js` +（有 style 时）`<name>.css`
- 不打包：浏览器原生 `<script type="module">` + importmap，依赖交给浏览器加载
- 不 tree-shake / 不 minify / 不分块：驱动层没有优化器这个概念

第十刀起**打破"不维护模块图"**：现在有一份 `.vjs-graph.json` 账本记 `.vue` import 边、内容摘要与产物清单，只用于增量编译、失效传播和历史产物回收；没有 HMR、没有 SSE、没有常驻进程，改完仍是跑一次 `xen vjs` + 浏览器 F5。`--no-graph` 可退回原来的"只看根目录"行为。

## 协议暗号

生成的 ESM 与 Vue 3 runtime 对齐：`_defineComponent`、`__name`、`__scopeId`、`setup(__props, { expose, emit })`、`__returned__`、`openBlock`/`createElementBlock`/`createElementVNode`、`_toDisplayString`、`_renderList`/`_Fragment`、`_withDirectives`/`_vModelText`/`_vModelCheckbox`/`_vModelRadio`/`_vModelSelect`/`_vModelDynamic`/`_toHandlers`/`_vShow`、`_createCommentVNode`、`_mergeProps`/`_guardReactiveProps`、`_normalizeClass`/`_normalizeStyle`，以及 `1 /* TEXT */`、`8 /* PROPS */`、`9 /* TEXT, PROPS */`、`16 /* FULL_PROPS */`、`256 /* UNKEYED_FRAGMENT */`、`64 /* STABLE_FRAGMENT */`、`-2 /* BAIL */`、`_cache` 形参、`__sfc__.render = render`。dev-only 的 `__hmrId`/HMR accept 一概不生成——HMR 是开发时设施，不是 Vue 3 语义。

## 当前支持

单/多根（Fragment）、嵌套元素、void element、静态/动态属性、`:prop`、`@event`、`v-if` / `v-else-if` / `v-else`（相邻兄弟合并成三元链）、`v-for="item in items"` / `item of items` / 三变量（含作用域局部变量）、`v-model`（含修饰符与 `v-model:arg` 自定义参数）、`v-show`、`v-html`、`v-text`、`v-pre` / `v-cloak`、无参 `v-bind`、静态文本与 `{{ }}` 混合、scoped CSS 复合选择器与 `:deep` / `:global` / `:slotted`、多个 `<style>` 段（scoped 与全局合并成一份 CSS）。`<script setup>` 的 import 提升、顶层绑定收集与 5 个编译期宏（含具名 `defineModel`）；组件 import / 具名与作用域插槽 / `<component :is>`。`lang="ts"` 明确拒绝。

本轮新增（更多 Vue 语法）：
- **`<template>` 透明块**：`<template v-if>` / `v-else-if` / `v-else` / `v-for`（含 `:key`）编成 `64 /* STABLE_FRAGMENT */`，不会渲染出 `<template>` 元素；每个 v-if 分支带编译期稳定 key，让 runtime 卸载重建两个 block —— 否则它们被当成同一 Fragment 复用，`dynamicChildren` 为空会整棵跳过 diff
- **原生 `v-model` 按控件类型分派**：`vModelText` / `vModelCheckbox` / `vModelRadio` / `vModelSelect` / `vModelDynamic`（`:type` 动态时）；`.lazy` / `.number` / `.trim` 仍走 directive 第 4 项
- **`v-bind` 修饰符**：`.camel` 转驼峰、`.prop` 用 `.` 前缀、`.attr` 用 `^` 前缀；冲突与未知修饰符带诊断拒载
- **无参 `v-on="obj"`**：`_toHandlers` + 必要时 `_mergeProps`，动态键走 `16 /* FULL_PROPS */`
- **事件后缀组合**：`once` / `capture` / `passive` 按 runtime `parseName` 的顺序拼，与书写顺序无关
- 实机对 `app/More.vue` 做 19 项浏览器断言：template 块渲染与切换、v-for 索引、checkbox/radio/select 双向、`:type` 动态切换、`.lazy.trim`、三种 bind 修饰符、`v-on` 对象语法、`capture+once` 只触发一次 —— **19/19 全 OK，控制台零错误**

第三刀新增：
- **事件/按键修饰符**：`@click.stop.prevent` → `_withModifiers`，`@keyup.enter` → `_withKeys`，`@click.once` / `.capture` / `.passive` → 官方事件名后缀 `onClickOnce` 等
- **动态指令参数**：`:[key]="val"` / `@[event]="fn"` → 计算属性名 + `16 /* FULL_PROPS */`（与 `PROPS` 排他），动态事件名走 `_toHandlerKey`
- **`v-once` / `v-memo`**：`_cache[i] || (_setBlockTracking(-1), ...)` 与 `_withMemo(deps, () => ..., _cache, i)`，缓存槽由编译器按序分配
- **`BAIL` 协议**：结构会变的子树按官方做法给父级 `-2 /* BAIL */`，runtime 关掉 block 优化走完整 diff；多根 Fragment 用 `64 /* STABLE_FRAGMENT */`。这是实机抓出来的一只真 bug：三元链与 v-for 的 VNode 因 `patchFlag=0` 不进 `dynamicChildren`，render 重跑了但 DOM 不更新

第四刀新增：
- **`<script setup>` 编译期宏**（第三张反射表）：`defineProps` / `defineEmits` → `props:` / `emits:` 字段 + `const x = __props` / `__emit` 绑定；`defineOptions` → `__sfc__` 字段 spread；`defineExpose` → `__expose({...})`。宏调用在产物里完全消失，是纯编译期展开。实机抓出并修了第二只真 bug：`__expose({ ping })` 最初放在 setup 开头，`const ping` 尚未初始化触发 TDZ，现在按官方形态放在 setup 末尾，selftest 专门断言顺序防回归
- **普通 `<script>` 与 `<script setup>` 并存**：`export default {...}` 拆成 `const __default__ = {...}` 再 spread 进 `_defineComponent({...})`，其余顶层语句/import 留在模块顶层
- **无参 `v-bind="obj"`**：走官方 `_mergeProps(_guardReactiveProps(obj), {...})` 形态 + `16 /* FULL_PROPS */`；`:class` / `:style` 走 `_normalizeClass` / `_normalizeStyle`
- **`_defineComponent`**：`__sfc__` 从裸对象字面量改成官方 compileScript 的 `defineComponent(...)` 包装，helper 按需 import

第五刀新增：
- **index.html 自动产出**（第四、第五张反射表）：挂载参数表 + HTML 片段表，六段按序号定序；`--no-index` / `--force-index` 开关、手写标记保护、`--out=` 自动带 runtime 标准件
- 实机抓出并修了一处 HTML 结构问题：生成标记后尾随的说明文字被浏览器当成 head 里的裸文本，导致 `<head>` 提前关闭、importmap 与 link 落入 body；现在标记与说明各自独立成注释

第六刀新增：
- **从目录输入**：`--dir=` / `--in=` / 目录位置参数，支持就地产出与 `--out=` 异地输出
- **两个小应用**：`app/Counter.vue` 与 `app/Palette.vue`，`www/` 是现成产物
- 写小应用时又撞出三处真边界并修掉：多行函数体内缩进的 `const` 被误收进 `__returned__`（现在只有顶格声明算顶层绑定）；静态 `class` 与 `:class` 生成重复对象键（现在合成官方 `normalizeClass([static, dyn])` 形态，`style` 同理）；`v-for` 局部变量用在 `:title` 上时错写成 `_ctx.c`（现在 bind 处理器也查 `ctx["locals"]`）。selftest 对三处都加了防回归断言

第七刀新增：
- **`app/Md.vue`**：夜间配色 + 简易 Markdown 解析器（`#` / `**` / 表格），把 `v-for` 嵌套、`v-if` 链、`v-html`、scoped + 全局双 style 段压在一个组件里
- **作用域表达式统一改写** `vjs_reflect.scope_expr`：所有指令处理器（bind / on / if / elseif / for / model / show / html / memo）与文本插值共用一套判定 —— 表达式以某个 `v-for` 局部变量开头时整体不加 `_ctx.` 前缀，支持 `b.type == 'h1'`、`b.html`、`r`、`c` 这类整体表达式；同前缀的 `blocks.length` 不会被名为 `b` 的 local 误伤。第七刀之前只有 bind 处理器做了简化版判定，写三层嵌套表格时其它处理器仍会错拼 `_ctx.b.head`
- 桌面验证中三处 FAIL 全是断言数字写错（表格数据行 4 不是 5、块数 8 不是 11、编辑后 3 不是 4），修正后 26/26 全 OK，不是实现 bug

第八刀新增：
- **`vuemd/` 纯 Vue 版**：Options API SFC + 索引 `v-for` + 对象字面量 `:class` + 内联事件语句 + CSS 变量，编译器补齐六处缺口（见上节），`xen vjs --dir=vuemd` 就地产出即可跑
- 实机对 `vuemd/VueMd.vue` 做 30 项浏览器断言：Options API 的 `props`/`computed`/`methods`、CSS 变量夜间配色、`#`/`**`/表格、四层带索引 `v-for` + `:key`、`v-show` 复合表达式、三元插值、内联 `@click` 与简单名 `@click` 的日/夜切换、`v-model` 实时重解析 —— **30/30 全 OK，控制台零错误**。中途 2 处 FAIL 又是断言数字写错（编辑后 3 块不是 4 块）

第九刀新增：
- **`sfc/` SFC src imports + Custom Blocks**：四段外链、三类 custom 块（含自闭合与 `lang`），`--info <file.vue>` 可查 descriptor
- 实机对 `sfc/App.vue` 做 21 项浏览器断言：三段外链内容正确渲染（props / `v-for` `:key` / scoped CSS 颜色 / computed）、`:class` 对象与 `v-model` 与内联 `@click` 交互、**页面 `fetch` 三个 custom 产物**（`App.docs.md` 文本、`App.route.json` 与 `App.i18n.json` 可解析且挂进 DOM）—— **21/21 全 OK，控制台零错误**。另验就地/异地输出、就地不覆盖源文件、互斥与缺失诊断、增删 `.vue` 自动跟随、JIT 三模式产物逐字节一致

第十刀新增：
- **`graph/` 三组件演示**：组件 import 边、具名插槽、`defineModel`、动态组件、`v-model` 三种修饰符、`v-for of` 三变量、`v-text`、`:deep` / `:global`
- **轻量模块图**：BFS 收边 + 拓扑序、内容摘要（含外链 src）、增量编译、失效向下游传播、历史产物回收；`--graph-info` / `--force` / `--no-graph` 三个开关
- 实机对 `graph/Parent.vue` 做 24 项浏览器断言：组件链渲染、具名插槽与回退、`defineModel` 双向、`:deep`/`:global` 颜色、动态组件切换与 `v-show`、`v-for of` 三变量、`v-text`、三种 `v-model` 修饰符 —— **24/24 全 OK，控制台零错误**。另验 JIT 三模式 9 个产物逐字节一致、依赖改动传播、新增/删除组件增删跟随、TS 拒绝 rc=1、零 `.tmp` 残留
- 写这一版撞出的 x-lang 边界：`re.finditer` 的 `match.start()/end()` 与 `str.find` 是**字节偏移**，而字符串切片按**码点**，中文源码里混用会切错段。当时 `<template>` 深度配对改成"把标签文本换成唯一 ASCII 标记再配对"，全程不碰偏移数字（收口层落地后已换成直接按码点偏移切片）；`>` / `+` / `~` 组合符也不再被挂 scopeId

第十一刀新增：
- **`slots/` 三层链演示**：作用域插槽（提供端 props + fallback、消费端解构）、`v-model:title` 自定义参数、具名 `defineModel('title')`、组件/元素无参 `v-bind`
- **模块图增强**：跨目录 import 边、循环依赖与同名冲突诊断、`--graph-info` 显示产物清单与本次重编标记
- 实机 16 项浏览器断言：组件链渲染、具名 defineModel 双向、无参 v-bind 透传 `id`/`data-*` 且与 scoped 共存、两处作用域插槽解构、默认插槽 props、slot fallback 未被误用、`:deep` 上色 —— **16/16 全 OK，控制台零错误**。另验六条编译路径、依赖改动传播到两层下游、增删组件回收、JIT 三模式 9 个产物逐字节一致、TS 拒绝 rc=1、零 `.tmp` 残留
- 写 selftest 时又撞了一次那个老坑：`os.path.join` / `os.path.isfile` 在 x-lang 里都不是合法写法（`os` 模块提供的是 `os.path_join` / `os.isfile` 这类扁平函数），点号会报 `'module' 没有属性 'path'`。已统一改掉

**明确不支持**：TS、动态指令参数带修饰符、`v-memo` 嵌套 `v-for` 的 keyed 形态、`withDefaults` 等需要类型的宏；`:slotted()` 是简化实现（给内部挂同一个 scopeId，未走官方 `-s` 后缀标记）。

## 写产物

`write_atomic` 走 `.tmp` + `os.rename`，半写状态对外不可见；`_x_/<entry>.e` 是 xen 自己的编译器缓存（路径+mtime+size+buildId）。vjs 自己那份 `.vjs-graph.json` 是第十刀起的轻量账本，与 xen 缓存互不干涉。

## 一处 x-lang 边界（实跑发现）

被 `import` 的模块里，`concept` 定义的名字**不是运行时全局**：模块内函数引用它报 `NameError`，`dir(模块)` 也看不到，`getattr` 取不到；入口模块（直接运行）内 `isinstance`/`instanceof`/`.__methods__` 全正常。所以本项目的 concept 校验放在 `src/vjscc.x` 入口侧。这是语言侧的观察，不影响 vjs 实现。
