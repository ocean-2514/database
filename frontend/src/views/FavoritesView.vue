<script setup>
import { onMounted, ref } from 'vue'
import { listFavorites } from '../api'
import PoemCard from '../components/PoemCard.vue'
const items = ref([]); const error = ref('')
onMounted(async () => { try { items.value = await listFavorites() } catch (e) { error.value = e.message } })
</script>
<template><section class="page"><p class="eyebrow">MY COLLECTION</p><h1 class="page-title">我的收藏</h1><p v-if="error" class="alert error">{{ error }}</p><div v-if="items.length" class="card-grid"><PoemCard v-for="x in items" :key="x.poem_id" :poem="x" /></div><div v-else class="empty">收藏夹还是空的，去邂逅一首喜欢的诗吧。</div></section></template>
