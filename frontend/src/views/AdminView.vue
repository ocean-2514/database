<script setup>
import { onMounted, reactive, ref } from 'vue'
import { api } from '../api'

const tab = ref('poems'); const poets = ref([]); const genres = ref([]); const poems = ref([]); const message = ref(''); const error = ref('')
const poetForm = reactive({ name: '', penName: '', gender: '', birthYear: '', deathYear: '', nationality: '中国', dynasty: '', biography: '' })
const genreForm = reactive({ genreName: '', description: '' })
const poemForm = reactive({ title: '', content: '', creationYear: '', poemForm: '自由诗', appreciation: '', poetId: '', genreIds: [] })

async function load() {
  error.value = ''
  try { [poets.value, genres.value, poems.value] = await Promise.all([api('/admin/poets'), api('/admin/genres'), api('/admin/poems')]) }
  catch (e) { error.value = e.message }
}
async function submit(type) {
  error.value = ''; message.value = ''
  try {
    const map = { poets: poetForm, genres: genreForm, poems: poemForm }
    await api(`/admin/${type}`, { method: 'POST', body: JSON.stringify(map[type]) })
    message.value = '保存成功，数据库目录已更新。'
    if (type === 'poets') Object.assign(poetForm, { name: '', penName: '', gender: '', birthYear: '', deathYear: '', nationality: '中国', dynasty: '', biography: '' })
    if (type === 'genres') Object.assign(genreForm, { genreName: '', description: '' })
    if (type === 'poems') Object.assign(poemForm, { title: '', content: '', creationYear: '', poemForm: '自由诗', appreciation: '', poetId: '', genreIds: [] })
    await load()
  } catch (e) { error.value = e.message }
}
async function toggleStatus(poem) {
  const status = poem.publication_status === 'published' ? 'withdrawn' : 'published'
  await api(`/admin/poems/${poem.poem_id}/status`, { method: 'PATCH', body: JSON.stringify({ status }) }); await load()
}
onMounted(load)
</script>

<template>
  <section class="page admin-page">
    <div class="admin-heading"><div><p class="eyebrow">ADMIN CONSOLE</p><h1 class="page-title">内容管理</h1></div><p>所有写入均由服务端使用参数化原生 SQL 完成。</p></div>
    <div class="admin-tabs"><button v-for="x in [{k:'poems',n:'诗歌'},{k:'poets',n:'诗人'},{k:'genres',n:'流派'}]" :key="x.k" :class="{active: tab===x.k}" @click="tab=x.k">{{ x.n }}管理</button></div>
    <p v-if="message" class="alert success">{{ message }}</p><p v-if="error" class="alert error">{{ error }}</p>

    <div v-if="tab === 'poems'" class="admin-grid">
      <form class="panel admin-form" @submit.prevent="submit('poems')"><h2>新增诗歌</h2><label>标题<input v-model.trim="poemForm.title" required /></label><label>诗人<select v-model="poemForm.poetId" required><option value="">请选择</option><option v-for="x in poets" :key="x.poet_id" :value="x.poet_id">{{ x.name }}</option></select></label><div class="year-row"><label>创作年份<input v-model="poemForm.creationYear" type="number" /></label><label>体裁<input v-model.trim="poemForm.poemForm" /></label></div><label>正文<textarea v-model="poemForm.content" rows="8" required /></label><label>赏析<textarea v-model="poemForm.appreciation" rows="4" /></label><fieldset><legend>所属流派</legend><label v-for="x in genres" :key="x.genre_id" class="check"><input v-model="poemForm.genreIds" type="checkbox" :value="x.genre_id" />{{ x.genre_name }}</label></fieldset><button class="primary full">保存诗歌</button></form>
      <div class="panel data-list"><h2>诗歌目录 <small>{{ poems.length }}</small></h2><div v-for="x in poems" :key="x.poem_id" class="data-row"><div><strong>{{ x.title }}</strong><span>{{ x.poet_name }} · {{ x.creation_year || '年份未详' }}</span></div><button :class="['status', x.publication_status]" @click="toggleStatus(x)">{{ x.publication_status === 'published' ? '已发布' : '已下架' }}</button></div></div>
    </div>

    <div v-else-if="tab === 'poets'" class="admin-grid">
      <form class="panel admin-form" @submit.prevent="submit('poets')"><h2>新增诗人</h2><label>姓名<input v-model.trim="poetForm.name" required /></label><div class="year-row"><label>笔名<input v-model.trim="poetForm.penName" /></label><label>性别<input v-model.trim="poetForm.gender" /></label></div><div class="year-row"><label>生年<input v-model="poetForm.birthYear" type="number" /></label><label>卒年<input v-model="poetForm.deathYear" type="number" /></label></div><div class="year-row"><label>国籍<input v-model.trim="poetForm.nationality" /></label><label>朝代 / 时期<input v-model.trim="poetForm.dynasty" /></label></div><label>简介<textarea v-model="poetForm.biography" rows="5" /></label><button class="primary full">保存诗人</button></form>
      <div class="panel data-list"><h2>诗人目录 <small>{{ poets.length }}</small></h2><div v-for="x in poets" :key="x.poet_id" class="data-row"><div><strong>{{ x.name }}</strong><span>{{ x.dynasty || '时期未详' }} · {{ x.birth_year || '?' }}—{{ x.death_year || '今' }}</span></div></div></div>
    </div>

    <div v-else class="admin-grid">
      <form class="panel admin-form" @submit.prevent="submit('genres')"><h2>新增流派</h2><label>流派名称<input v-model.trim="genreForm.genreName" required /></label><label>说明<textarea v-model="genreForm.description" rows="6" /></label><button class="primary full">保存流派</button></form>
      <div class="panel data-list"><h2>流派目录 <small>{{ genres.length }}</small></h2><div v-for="x in genres" :key="x.genre_id" class="data-row"><div><strong>{{ x.genre_name }}</strong><span>{{ x.description || '暂无说明' }}</span></div></div></div>
    </div>
  </section>
</template>
