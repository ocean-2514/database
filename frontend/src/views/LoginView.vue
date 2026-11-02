<script setup>
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { api, saveSession } from '../api'

const router = useRouter()
const mode = ref('login')
const form = reactive({ account: '', username: '', email: '', password: '' })
const error = ref(''); const loading = ref(false)

async function submit() {
  loading.value = true; error.value = ''
  try {
    const data = mode.value === 'login'
      ? await api('/auth/login', { method: 'POST', body: JSON.stringify({ account: form.account, password: form.password }) })
      : await api('/auth/register', { method: 'POST', body: JSON.stringify({ username: form.username, email: form.email, password: form.password }) })
    saveSession(data); router.push(data.role === 'admin' ? '/admin' : '/')
  } catch (e) { error.value = e.message }
  finally { loading.value = false }
}
</script>

<template>
  <section class="auth-page">
    <div class="auth-copy"><p class="eyebrow">MEMBERSHIP</p><h1>把喜欢的诗，<br><em>留在自己的书页里</em></h1><p>登录后可评分、评论和收藏诗歌。管理员还可维护诗人与作品目录。</p></div>
    <form class="auth-card panel" @submit.prevent="submit">
      <div class="tab-row"><button type="button" :class="{active: mode === 'login'}" @click="mode='login'">登录</button><button type="button" :class="{active: mode === 'register'}" @click="mode='register'">注册</button></div>
      <label v-if="mode === 'login'">用户名或邮箱<input v-model.trim="form.account" autocomplete="username" required /></label>
      <template v-else><label>用户名<input v-model.trim="form.username" minlength="2" maxlength="50" required /></label><label>邮箱<input v-model.trim="form.email" type="email" required /></label></template>
      <label>密码<input v-model="form.password" type="password" minlength="6" maxlength="72" autocomplete="current-password" required /></label>
      <p v-if="error" class="alert error">{{ error }}</p>
      <button class="primary full" :disabled="loading">{{ loading ? '请稍候…' : mode === 'login' ? '进入诗笺' : '创建账号' }}</button>
      <small>演示账号密码请以项目交付说明为准；服务端只保存 BCrypt 哈希。</small>
    </form>
  </section>
</template>
