import { createApp } from 'vue'
import { createRouter, createWebHistory } from 'vue-router'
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
