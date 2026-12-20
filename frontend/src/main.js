import { createApp } from 'vue'
import { createRouter, createWebHistory } from 'vue-router'
// 自托管字体（@fontsource / lxgw-wenkai-webfont），构建时一并打包，运行时不请求外链
import '@fontsource/noto-serif-sc/400.css'
import '@fontsource/noto-serif-sc/600.css'
import '@fontsource/noto-serif-sc/700.css'
import '@fontsource/inter/400.css'
import '@fontsource/inter/500.css'
import '@fontsource/inter/600.css'
import '@fontsource/ma-shan-zheng/400.css'
import 'lxgw-wenkai-webfont/lxgwwenkai-regular.css'
import 'lxgw-wenkai-webfont/lxgwwenkai-bold.css'
import App from './App.vue'
import HomeView from './views/HomeView.vue'
import PoemView from './views/PoemView.vue'
import LoginView from './views/LoginView.vue'
import FavoritesView from './views/FavoritesView.vue'
import AdminView from './views/AdminView.vue'
import './style.css'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    { path: '/', component: HomeView },
    { path: '/poems/:id', component: PoemView },
    { path: '/login', component: LoginView },
    { path: '/favorites', component: FavoritesView, meta: { auth: true } },
    { path: '/admin', component: AdminView, meta: { admin: true } }
  ],
  scrollBehavior: () => ({ top: 0 })
})

router.beforeEach((to) => {
  const user = JSON.parse(localStorage.getItem('poetry_user') || 'null')
  if (to.meta.auth && !user) return '/login'
  if (to.meta.admin && user?.role !== 'admin') return '/'
})

createApp(App).use(router).mount('#app')
