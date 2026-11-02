<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api, currentUser } from '../api'

const route = useRoute(); const router = useRouter()
const poem = ref(null); const error = ref(''); const comment = ref(''); const rating = ref(0); const favoriteType = ref('默认')
const user = currentUser()
const own = (item) => user && (user.role === 'admin' || Number(item.user_id) === Number(user.userId))
const lines = computed(() => poem.value?.content?.split('\n') || [])

async function load() {
  try { poem.value = await api(`/poems/${route.params.id}`); rating.value = poem.value.myRating || 0; favoriteType.value = poem.value.favoriteType || '默认' }
  catch (e) { error.value = e.message }
}
function needLogin() { if (!user) { router.push('/login'); return true } return false }
async function rate(score) { if (needLogin()) return; await api(`/poems/${route.params.id}/rating`, { method: 'PUT', body: JSON.stringify({ score }) }); await load() }
async function toggleFavorite() {
  if (needLogin()) return
  await api(`/poems/${route.params.id}/favorite`, poem.value.favorite ? { method: 'DELETE' } : { method: 'PUT', body: JSON.stringify({ favoriteType: favoriteType.value }) }); await load()
}
async function postComment() { if (needLogin() || !comment.value.trim()) return; await api(`/poems/${route.params.id}/comments`, { method: 'POST', body: JSON.stringify({ content: comment.value }) }); comment.value = ''; await load() }
async function removeComment(id) { if (confirm('确定删除这条评论吗？')) { await api(`/comments/${id}`, { method: 'DELETE' }); await load() } }
onMounted(load)
</script>

<template>
  <p v-if="error" class="alert error page-alert">{{ error }}</p>
  <article v-else-if="poem" class="poem-detail">
    <header class="detail-title"><p class="eyebrow">{{ poem.dynasty || '年代未详' }} · {{ poem.poem_form || '诗歌' }}</p><h1>{{ poem.title }}</h1><p>〔{{ poem.nationality || '中国' }}〕{{ poem.poet_name }}<span v-if="poem.pen_name"> · {{ poem.pen_name }}</span></p></header>
    <div class="detail-layout">
      <section class="poem-paper">
        <div class="poem-lines"><p v-for="(line, i) in lines" :key="i" :class="{blank: !line}">{{ line || '　' }}</p></div>
        <div class="paper-meta"><span>{{ poem.word_count }} 字</span><span>创作于 {{ poem.creation_year || '未知' }} 年</span><span>{{ poem.genres || '未分类' }}</span></div>
      </section>
      <aside class="detail-side">
        <div class="metric-box"><strong>{{ Number(poem.avg_score || 0).toFixed(1) }}</strong><div><span class="stars">★★★★★</span><small>{{ poem.rating_count }} 人评分</small></div></div>
        <div class="rating-control"><span>我的评分</span><button v-for="n in 5" :key="n" :class="{selected: n <= rating}" @click="rate(n)">★</button></div>
        <label class="favorite-type">收藏分类<input v-model.trim="favoriteType" maxlength="50" /></label>
        <button class="secondary full" @click="toggleFavorite">{{ poem.favorite ? '取消收藏' : '收藏这首诗' }}</button>
        <dl><dt>作者</dt><dd>{{ poem.poet_name }}</dd><dt>收录诗集</dt><dd>{{ poem.collections || '暂无' }}</dd><dt>评论 / 收藏</dt><dd>{{ poem.comment_count }} / {{ poem.favorite_count }}</dd></dl>
      </aside>
    </div>
    <section class="appreciation section-block"><p class="eyebrow">APPRECIATION</p><h2>作品赏析</h2><p>{{ poem.appreciation || '暂未收录赏析。' }}</p></section>
    <section class="comments section-block">
      <p class="eyebrow">DISCUSSION</p><h2>读者评论 <small>{{ poem.comment_count }}</small></h2>
      <form class="comment-form" @submit.prevent="postComment"><textarea v-model="comment" maxlength="2000" :placeholder="user ? '写下你的阅读感受……' : '登录后参与评论'" :disabled="!user"></textarea><button class="primary" :disabled="!user || !comment.trim()">发表评论</button></form>
      <div v-for="item in poem.comments" :key="item.comment_id" class="comment-item"><div class="comment-avatar">{{ item.username.slice(0,1).toUpperCase() }}</div><div><div class="comment-head"><strong>{{ item.username }}</strong><time>{{ String(item.created_at).replace('T',' ') }}</time></div><p>{{ item.content }}</p><button v-if="own(item)" class="text-button danger" @click="removeComment(item.comment_id)">删除</button></div></div>
      <div v-if="!poem.comments.length" class="empty compact">还没有评论，来写下第一条吧。</div>
    </section>
  </article>
  <div v-else class="empty">正在展开诗笺……</div>
</template>
