<script setup>
import { computed, nextTick, onBeforeUnmount, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { addComment, addFavorite, cancelFavorite, currentUser, deleteComment, getPoem, ratePoem } from '../api'
import { buildStanzas, getPoemKeywords } from '../poemKeywords'

const route = useRoute(); const router = useRouter()
const poem = ref(null); const error = ref(''); const comment = ref(''); const rating = ref(0); const favoriteType = ref('默认')
const actionError = ref(''); const commentError = ref('')
const user = ref(currentUser())
// 页面停留期间登录状态可能变化（退出、会话过期），变化后按新的状态重新加载评分和收藏信息
const syncUser = () => { const next = currentUser(); if (next?.userId !== user.value?.userId) { user.value = next; load() } }
// 评论列表不返回 user_id，按用户名判断属主
const own = (item) => user.value && (user.value.role === 'admin' || item.username === user.value.username)

// 正文按空行分节，并对重点词表里的词做首次出现高亮
const keywords = computed(() => getPoemKeywords(poem.value))
const stanzas = computed(() => buildStanzas(poem.value?.content, keywords.value))

// 长诗超出诗笺高度时在诗笺内部滚动，并显示"向下滚动"提示
const poemLinesEl = ref(null)
const canScroll = ref(false)
const atEnd = ref(true)

function updatePoemScroll() {
  const el = poemLinesEl.value
  if (!el) return
  const can = el.scrollHeight > el.clientHeight + 2
  const end = el.scrollTop + el.clientHeight >= el.scrollHeight - 4
  canScroll.value = can
  atEnd.value = !can || end
}

async function load() {
  error.value = ''
  try {
    const nextPoem = await getPoem(route.params.id, user.value)
    // 仅切换到另一首诗时回到正文顶部；评分、收藏、评论后刷新保持当前阅读位置
    const switched = !poem.value || poem.value.poem_id !== nextPoem.poem_id
    poem.value = nextPoem
    rating.value = nextPoem.myRating || 0
    favoriteType.value = nextPoem.favoriteType || '默认'
    await nextTick()
    if (switched && poemLinesEl.value) poemLinesEl.value.scrollTop = 0
    updatePoemScroll()
  } catch (e) { error.value = e.message }
}
function needLogin() { if (!user.value) { router.push('/login'); return true } return false }
async function rate(score) {
  if (needLogin()) return
  actionError.value = ''
  try { await ratePoem(route.params.id, score); await load() } catch (e) { actionError.value = e.message }
}
async function toggleFavorite() {
  if (needLogin()) return
  actionError.value = ''
  try {
    if (poem.value.favorite) await cancelFavorite(route.params.id)
    else await addFavorite(route.params.id, favoriteType.value)
    await load()
  } catch (e) { actionError.value = e.message }
}
async function postComment() {
  if (needLogin() || !comment.value.trim()) return
  commentError.value = ''
  try { await addComment(route.params.id, comment.value); comment.value = ''; await load() } catch (e) { commentError.value = e.message }
}
async function removeComment(id) {
  if (!confirm('确定删除这条评论吗？')) return
  commentError.value = ''
  try { await deleteComment(id); await load() } catch (e) { commentError.value = e.message }
}
onMounted(() => {
  window.addEventListener('auth-changed', syncUser)
  window.addEventListener('resize', updatePoemScroll)
  load()
  // 字体加载完成后行高可能变化，重新判断是否需要滚动提示
  if (document.fonts?.ready) document.fonts.ready.then(updatePoemScroll)
})
onBeforeUnmount(() => {
  window.removeEventListener('auth-changed', syncUser)
  window.removeEventListener('resize', updatePoemScroll)
})
</script>

<template>
  <p v-if="error" class="alert error page-alert">{{ error }}</p>
  <article v-else-if="poem" class="poem-detail">
    <header class="detail-title"><p class="eyebrow">{{ poem.creation_year ? poem.creation_year + ' 年' : '年份未详' }} · {{ poem.poem_form || '诗歌' }}</p><h1>{{ poem.title }}</h1><p>〔{{ poem.nationality || '中国' }}〕{{ poem.poet_name }}<span v-if="poem.pen_name"> · {{ poem.pen_name }}</span></p></header>
    <div class="detail-layout">
      <section class="poem-paper" :class="{ 'can-scroll': canScroll, 'at-end': atEnd }">
        <div class="poem-scroll">
          <div ref="poemLinesEl" class="poem-lines" tabindex="0" aria-label="诗歌正文，超出时可滚动阅读" @scroll.passive="updatePoemScroll">
            <div v-for="(stanza, si) in stanzas" :key="si" class="stanza" :class="{ right: si % 2 === 1 }">
              <p v-for="(line, li) in stanza" :key="li"><span v-for="(part, pi) in line" :key="pi" :class="{ kw: part.kw }">{{ part.text }}</span></p>
            </div>
          </div>
          <span class="poem-scroll-hint" aria-hidden="true">向下滚动阅读全诗</span>
        </div>
        <div class="paper-meta"><span>{{ poem.word_count }} 字</span><span>创作于 {{ poem.creation_year || '未知' }} 年</span><span>{{ poem.genres || '未分类' }}</span></div>
      </section>
      <aside class="detail-side">
        <div class="metric-box"><strong>{{ Number(poem.avg_score || 0).toFixed(1) }}</strong><div><span class="stars">★★★★★</span><small>{{ poem.rating_count }} 人评分</small></div></div>
        <div class="rating-control"><span>我的评分</span><button v-for="n in 5" :key="n" :class="{selected: n <= rating}" @click="rate(n)">★</button></div>
        <label class="favorite-type">收藏分类<input v-model.trim="favoriteType" maxlength="50" /></label>
        <button class="secondary full" @click="toggleFavorite">{{ poem.favorite ? '取消收藏' : '收藏这首诗' }}</button>
        <p v-if="actionError" class="alert error">{{ actionError }}</p>
        <dl><dt>作者</dt><dd>{{ poem.poet_name }}</dd><dt>收录诗集</dt><dd>{{ poem.collections || '暂无' }}</dd><dt>评论 / 收藏</dt><dd>{{ poem.comment_count }} / {{ poem.favorite_count }}</dd></dl>
      </aside>
    </div>
    <section class="appreciation section-block"><p class="eyebrow">APPRECIATION</p><h2>作品赏析</h2><p>{{ poem.appreciation || '暂未收录赏析。' }}</p></section>
    <section class="comments section-block">
      <p class="eyebrow">DISCUSSION</p><h2>读者评论 <small>{{ poem.comment_count }}</small></h2>
      <form class="comment-form" @submit.prevent="postComment"><textarea v-model="comment" maxlength="1000" :placeholder="user ? '写下你的阅读感受……' : '登录后参与评论'" :disabled="!user"></textarea><button class="primary" :disabled="!user || !comment.trim()">发表评论</button></form>
      <p v-if="commentError" class="alert error">{{ commentError }}</p>
      <div v-for="item in poem.comments" :key="item.comment_id" class="comment-item"><div class="comment-avatar">{{ item.username.slice(0,1).toUpperCase() }}</div><div><div class="comment-head"><strong>{{ item.username }}</strong><time>{{ String(item.created_at).replace('T',' ') }}</time></div><p>{{ item.content }}</p><button v-if="own(item)" class="text-button danger" @click="removeComment(item.comment_id)">删除</button></div></div>
      <div v-if="!poem.comments.length" class="empty compact">还没有评论，来写下第一条吧。</div>
    </section>
  </article>
  <div v-else class="empty">正在展开诗笺……</div>
</template>
