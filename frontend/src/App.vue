<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api, clearSession, currentUser, fetchMe, saveSession } from './api'
import PageBackdrop from './components/PageBackdrop.vue'

const route = useRoute()
const router = useRouter()
const user = ref(currentUser())
const syncUser = () => { user.value = currentUser() }

// 只有检索页与诗歌详情页铺背景装饰层，其余页面保持干净的纸底
const backdropVariant = computed(() => {
  if (route.path === '/') return 'home'
  if (route.path.startsWith('/poems/')) return 'detail'
  return ''
})

// Cookie 会话 30 分钟过期而本地缓存不会，启动时以服务端状态校正本地缓存的用户信息
async function restoreSession() {
  try {
    const me = await fetchMe()
    if (me) saveSession(me)
    else if (user.value) clearSession()
  } catch { /* 后端暂不可达时保留本地缓存 */ }
}

onMounted(() => { window.addEventListener('auth-changed', syncUser); restoreSession() })
onBeforeUnmount(() => window.removeEventListener('auth-changed', syncUser))

async function logout() {
  try { await api('/auth/logout', { method: 'POST' }) } catch { /* 本地会话仍需清理 */ }
  clearSession()
  router.push('/')
}
</script>

<template>
  <div class="shell">
    <PageBackdrop v-if="backdropVariant" :variant="backdropVariant" />
    <header class="site-header">
      <RouterLink class="brand" to="/">
        <span class="brand-mark">诗</span>
        <span><b>诗笺</b><small>POETRY ARCHIVE</small></span>
      </RouterLink>
      <nav>
        <RouterLink to="/">诗歌检索</RouterLink>
        <RouterLink v-if="user" to="/favorites">我的收藏</RouterLink>
        <RouterLink v-if="user?.role === 'admin'" to="/admin">内容管理</RouterLink>
        <RouterLink v-if="!user" class="nav-action" to="/login">登录 / 注册</RouterLink>
        <button v-else class="nav-user" @click="logout">{{ user.username }} · 退出</button>
      </nav>
    </header>
    <main><RouterView /></main>
    <footer>数据库系统原理课程设计 · 诗歌信息检索与赏析管理系统</footer>
  </div>
</template>
