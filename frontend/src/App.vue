<script setup>
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { api, clearSession, currentUser } from './api'

const router = useRouter()
const user = ref(currentUser())
const syncUser = () => { user.value = currentUser() }
onMounted(() => window.addEventListener('auth-changed', syncUser))
onBeforeUnmount(() => window.removeEventListener('auth-changed', syncUser))

async function logout() {
  try { await api('/auth/logout', { method: 'POST' }) } catch { /* 本地会话仍需清理 */ }
  clearSession()
  router.push('/')
}
</script>

<template>
  <div class="shell">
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
