<script setup>
defineProps({ poem: { type: Object, required: true } })
</script>

<template>
  <RouterLink class="poem-card" :to="`/poems/${poem.poem_id}`">
    <div class="card-topline"><span>{{ poem.creation_year ? poem.creation_year + ' 年' : '年份未详' }}</span><span>{{ poem.poem_form || '诗歌' }}</span></div>
    <h3>{{ poem.title }}</h3>
    <p class="poet-name">{{ poem.poet_name }}</p>
    <div class="card-metrics">
      <span>★ {{ Number(poem.avg_score || 0).toFixed(1) }}</span>
      <span>{{ poem.comment_count || 0 }} 条评论</span>
      <span>{{ poem.word_count }} 字</span>
    </div>
  </RouterLink>
</template>
