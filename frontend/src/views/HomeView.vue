<script setup>
import { computed, nextTick, onMounted, reactive, ref } from 'vue'
import { listGenres, searchPoems } from '../api'
import PoemCard from '../components/PoemCard.vue'

function defaults() {
  return {
    keyword: '', poet: '', genre: [], yearFrom: '', yearTo: '', year: '', collectionName: '',
    excludedKeyword: '', excludedPoet: '', excludedGenre: [], excludedYear: '', excludedCollectionName: '',
    sort: 'newest', page: 1, size: 9
  }
}

const form = reactive(defaults())
const genres = ref([])
const exclusions = ref(null)

// 保留诗题中的中文逗号，如《面朝大海，春暖花开》。
function terms(text) {
  return text.split(/[、,]/).map(item => item.trim()).filter(Boolean)
}

function searchParams() {
  const { poet, excludedPoet, ...params } = form
  for (const key of ['keyword', 'excludedKeyword', 'collectionName', 'excludedCollectionName', 'year', 'excludedYear']) {
    params[key] = terms(params[key])
  }
  for (const [input, names, ids] of [[poet, 'poetName', 'poetId'], [excludedPoet, 'excludedPoetName', 'excludedPoetId']]) {
    const values = terms(input)
    params[names] = values.filter(v => !v.startsWith('#'))
    params[ids] = values.filter(v => v.startsWith('#')).map(v => v.slice(1))
  }
  return params
}

const excludedCount = computed(() => form.excludedGenre.length +
  [form.excludedKeyword, form.excludedPoet, form.excludedCollectionName, form.excludedYear]
    .reduce((sum, value) => sum + terms(value).length, 0))

function toggleGenre(key, name) {
  const selected = form[key]
  if (selected.includes(name)) form[key] = selected.filter(value => value !== name)
  else selected.push(name)
}

const result = ref({ items: [], total: 0, pages: 0, page: 1 })
const loading = ref(false)
const error = ref('')

const results = ref(null)
let latestRequest = 0

async function load(reset = false, showResults = true) {
  if (reset) form.page = 1
  const request = ++latestRequest
  loading.value = true
  error.value = ''
  try {
    const data = await searchPoems(searchParams())
    if (request === latestRequest) result.value = data
  } catch (e) {
    if (request === latestRequest) error.value = e.message
  } finally {
    if (request === latestRequest) loading.value = false
  }
  if (showResults && request === latestRequest) {
    await nextTick()
    results.value?.scrollIntoView({ block: 'start' })
  }
}

function clearFilters() {
  Object.assign(form, defaults())
  exclusions.value.open = false
  load()
}

onMounted(async () => {
  try { genres.value = await listGenres() } catch (e) { error.value = e.message }
  load(false, false)
})
</script>

<template>
  <section class="hero">
    <p class="eyebrow">在字句之间，重逢一首诗</p>
    <h1>寻诗，也寻见<br><em>时间的回声</em></h1>
    <form class="search-bar" @submit.prevent="load(true)">
      <svg class="search-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" aria-hidden="true">
        <circle cx="11" cy="11" r="6.5"/><path d="M16 15.8l4.6 4.6"/>
      </svg>
      <input v-model.trim="form.keyword" placeholder="搜标题或正文，多个词用顿号隔开" aria-label="关键词" />
      <button class="primary" type="submit">检索诗歌</button>
    </form>
  </section>

  <section class="content-grid">
    <form class="filters panel" @submit.prevent="load(true)">
      <div class="section-heading"><h2>组合筛选</h2><button type="button" class="text-button" @click="clearFilters">重置</button></div>
      <p class="filter-hint">多项用顿号分隔，同一栏匹配任一项。</p>
      <label>诗人<input v-model.trim="form.poet" placeholder="徐志摩、戴望舒 或 #1" /></label>
      <fieldset>
        <legend>流派 · 可多选</legend>
        <button v-for="g in genres" :key="g.genre_id" type="button" :aria-pressed="form.genre.includes(g.genre_name)"
                @click="toggleGenre('genre', g.genre_name)">{{ g.genre_name }}</button>
      </fieldset>
      <label>诗集<input v-model.trim="form.collectionName" placeholder="新月诗选、朦胧诗选" /></label>
      <div class="year-row"><label>起始年份<input v-model="form.yearFrom" type="number" /></label><label>结束年份<input v-model="form.yearTo" type="number" /></label></div>
      <label>指定年份<input v-model.trim="form.year" placeholder="1927、1928" /></label>
      <details ref="exclusions">
        <summary>排除条件<span v-if="excludedCount">{{ excludedCount }} 项</span></summary>
        <p class="filter-hint">命中以下任一条件的诗歌将被隐藏。</p>
        <label>排除关键词<input v-model.trim="form.excludedKeyword" placeholder="标题或正文中的词" /></label>
        <label>排除诗人<input v-model.trim="form.excludedPoet" placeholder="姓名或 #编号" /></label>
        <fieldset>
          <legend>排除流派</legend>
          <button v-for="g in genres" :key="g.genre_id" type="button" :aria-pressed="form.excludedGenre.includes(g.genre_name)"
                  @click="toggleGenre('excludedGenre', g.genre_name)">{{ g.genre_name }}</button>
        </fieldset>
        <label>排除诗集<input v-model.trim="form.excludedCollectionName" placeholder="诗集名称" /></label>
        <label>排除年份<input v-model.trim="form.excludedYear" placeholder="1926、1927" /></label>
      </details>
      <button class="secondary full" type="submit">应用筛选</button>
    </form>

    <div ref="results" class="results">
      <div class="result-header">
        <div><p class="eyebrow">ARCHIVE</p><h2>共找到 {{ result.total }} 首诗</h2></div>
        <select v-model="form.sort" @change="load(true)"><option value="newest">最新收录</option><option value="score">评分优先</option><option value="title">标题排序</option></select>
      </div>
      <p v-if="error" class="alert error">{{ error }}</p>
      <div v-if="loading" class="empty">正在翻阅诗笺……</div>
      <div v-else-if="result.items.length" class="card-grid"><PoemCard v-for="poem in result.items" :key="poem.poem_id" :poem="poem" /></div>
      <div v-else class="empty">没有找到符合条件的诗歌，试试放宽筛选条件。</div>
      <div v-if="result.pages > 1" class="pagination">
        <button :disabled="form.page <= 1" @click="form.page--; load()">上一页</button>
        <span>第 {{ form.page }} / {{ result.pages }} 页</span>
        <button :disabled="form.page >= result.pages" @click="form.page++; load()">下一页</button>
      </div>
    </div>
  </section>
</template>

<style scoped>
.results { scroll-margin-top: 100px; }
.filters { position: static; }
.filters h2 { margin: 0; }
.filter-hint { font-size: 12px; line-height: 1.7; color: var(--muted); margin: 10px 0; }
.filters fieldset { padding: 0; margin: 0; border: 0; display: flex; flex-wrap: wrap; gap: 6px; }
.filters legend { padding: 0 0 9px; font-size: 12px; color: var(--muted); }
.filters fieldset button { border: 1px solid var(--line); background: var(--white); color: var(--ink); font-size: 12px; padding: 6px 9px; }
.filters fieldset button[aria-pressed="true"] { background: var(--red); color: white; border-color: var(--red); }
.filters details { margin-bottom: 18px; border-bottom: 1px solid var(--line); }
.filters summary { color: var(--red); cursor: pointer; font-size: 14px; padding: 4px 0 14px; }
.filters summary span { float: right; font-size: 12px; }
.filters input:focus { border-color: var(--red); }
.year-row label { margin: 0; }
.search-bar input { min-width: 0; width: 100%; }
</style>
