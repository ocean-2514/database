<script setup>
import { onMounted, reactive, ref } from 'vue'
import { api, queryString } from '../api'
import PoemCard from '../components/PoemCard.vue'

const form = reactive({ keyword: '', poet: '', dynasty: '', genre: '', collection: '', yearFrom: '', yearTo: '', form: '', sort: 'newest', page: 1, size: 9 })
const result = ref({ items: [], total: 0, pages: 0, page: 1 })
const options = ref({ dynasties: [], genres: [], collections: [], forms: [] })
const loading = ref(false)
const error = ref('')

async function load(reset = false) {
  if (reset) form.page = 1
  loading.value = true; error.value = ''
  try { result.value = await api(`/poems?${queryString(form)}`) }
  catch (e) { error.value = e.message }
  finally { loading.value = false }
}

function clearFilters() {
  Object.assign(form, { keyword: '', poet: '', dynasty: '', genre: '', collection: '', yearFrom: '', yearTo: '', form: '', sort: 'newest', page: 1, size: 9 })
  load()
}

onMounted(async () => {
  try { options.value = await api('/catalog/options') } catch (e) { error.value = e.message }
  load()
})
</script>

<template>
  <section class="hero">
    <p class="eyebrow">在字句之间，重逢一首诗</p>
    <h1>寻诗，也寻见<br><em>时间的回声</em></h1>
    <form class="search-bar" @submit.prevent="load(true)">
      <input v-model.trim="form.keyword" placeholder="输入标题或正文关键词……" aria-label="关键词" />
      <button class="primary" type="submit">检索诗歌</button>
    </form>
  </section>

  <section class="content-grid">
    <aside class="filters panel">
      <div class="section-heading"><h2>组合筛选</h2><button class="text-button" @click="clearFilters">重置</button></div>
      <label>诗人<input v-model.trim="form.poet" placeholder="如：徐志摩" /></label>
      <label>朝代 / 时期<select v-model="form.dynasty"><option value="">全部时期</option><option v-for="x in options.dynasties" :key="x">{{ x }}</option></select></label>
      <label>流派<select v-model="form.genre"><option value="">全部流派</option><option v-for="x in options.genres" :key="x.genre_id" :value="x.genre_name">{{ x.genre_name }}</option></select></label>
      <label>诗集<select v-model="form.collection"><option value="">全部诗集</option><option v-for="x in options.collections" :key="x.collection_id" :value="x.collection_name">{{ x.collection_name }}</option></select></label>
      <label>体裁<select v-model="form.form"><option value="">全部体裁</option><option v-for="x in options.forms" :key="x">{{ x }}</option></select></label>
      <div class="year-row"><label>起始年份<input v-model="form.yearFrom" type="number" /></label><label>结束年份<input v-model="form.yearTo" type="number" /></label></div>
      <button class="secondary full" @click="load(true)">应用筛选</button>
    </aside>

    <div class="results">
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
