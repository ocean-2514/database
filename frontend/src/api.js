const API_BASE = import.meta.env.VITE_API_BASE || '/api'

// ---------------- 会话 ----------------
// 登录状态由服务端下发的 JSESSIONID Cookie 维护（请求统一带 credentials），
// 本地只缓存用于界面显示和路由守卫的用户信息，不再保存 token。

export function currentUser() {
  const raw = localStorage.getItem('poetry_user')
  try { return raw ? JSON.parse(raw) : null } catch { return null }
}

export function saveSession(user) {
  localStorage.setItem('poetry_user', JSON.stringify(user))
  window.dispatchEvent(new Event('auth-changed'))
}

export function clearSession() {
  localStorage.removeItem('poetry_user')
  window.dispatchEvent(new Event('auth-changed'))
}

// ---------------- 请求封装 ----------------

// 后端统一返回 { code, message, data }：登录/管理员校验失败是 HTTP 401/403，
// 其余业务错误是 HTTP 200 但 code 不是 200，两种都要当作失败。
export async function api(path, options = {}) {
  const headers = { ...(options.body ? { 'Content-Type': 'application/json' } : {}), ...options.headers }
  let response
  try { response = await fetch(`${API_BASE}${path}`, { ...options, headers, credentials: 'include' }) }
  catch { throw new Error('网络连接失败，请确认后端服务已启动') }
  const payload = response.status === 204 ? null : await response.json().catch(() => null)
  if (!response.ok) {
    if (response.status === 401) clearSession()
    throw new Error(payload?.message || (response.status >= 500 ? `服务异常（${response.status}），请确认后端服务已启动` : `请求失败（${response.status}）`))
  }
  if (payload && payload.code !== 200) throw new Error(payload.message || '请求失败')
  return payload ? payload.data : null
}

export function queryString(params) {
  const query = new URLSearchParams()
  Object.entries(params).forEach(([key, value]) => {
    if (value !== '' && value !== null && value !== undefined) query.set(key, value)
  })
  return query.toString()
}

// ---------------- 字段转换 ----------------
// 后端返回 camelCase，这里转换成页面模板原有的 snake_case，模板无需大改。

function rename(row, fields) {
  return Object.fromEntries(fields.map(([from, to]) => [to, row[from]]))
}

const POEM_FIELDS = [['poemId', 'poem_id'], ['title', 'title'], ['poetName', 'poet_name'], ['createYear', 'creation_year'], ['form', 'poem_form'], ['wordCount', 'word_count'], ['avgScore', 'avg_score'], ['ratingCount', 'rating_count'], ['commentCount', 'comment_count'], ['favoriteCount', 'favorite_count']]
const DETAIL_FIELDS = [...POEM_FIELDS, ['content', 'content'], ['appreciation', 'appreciation'], ['poetId', 'poet_id'], ['penName', 'pen_name'], ['birthYear', 'birth_year'], ['deathYear', 'death_year'], ['nationality', 'nationality'], ['genres', 'genres'], ['collections', 'collections']]

export function toPoem(row) { return rename(row, POEM_FIELDS) }
export function toPoemDetail(row) { return rename(row, DETAIL_FIELDS) }
export function toGenre(row) { return rename(row, [['genreId', 'genre_id'], ['name', 'genre_name'], ['description', 'description']]) }
export function toPoet(row) { return rename(row, [['poetId', 'poet_id'], ['name', 'name'], ['penName', 'pen_name'], ['gender', 'gender'], ['birthYear', 'birth_year'], ['deathYear', 'death_year'], ['nationality', 'nationality'], ['biography', 'biography']]) }
export function toComment(row) { return rename(row, [['commentId', 'comment_id'], ['username', 'username'], ['content', 'content'], ['commentTime', 'created_at'], ['likeCount', 'like_count']]) }

// 后端分页 { total, page, pageSize, list } → 页面原有 { items, total, pages, page }
function toPage(data) {
  return { items: data.list.map(toPoem), total: data.total, pages: Math.ceil(data.total / data.pageSize), page: data.page }
}

// 后端单页上限 50 条；页面需要完整列表的接口在这里逐页取完
async function fetchAll(path) {
  const url = (page) => `${path}${path.includes('?') ? '&' : '?'}page=${page}&pageSize=50`
  const first = await api(url(1))
  const rest = await Promise.all(Array.from({ length: Math.ceil(first.total / first.pageSize) - 1 }, (_, i) => api(url(i + 2))))
  return [...first.list, ...rest.flatMap((page) => page.list)]
}

// ---------------- 认证 ----------------

function toUser(data) {
  return { userId: data.userId, username: data.username, email: data.email, role: data.role }
}

export function login(username, password) {
  return api('/auth/login', { method: 'POST', body: JSON.stringify({ username, password }) }).then(toUser)
}

export async function register({ username, email, password }) {
  // 后端注册接口只创建账号、不建立会话；注册后立即登录，保持“注册后直接进入”的原有体验
  await api('/auth/register', { method: 'POST', body: JSON.stringify({ username, email, password }) })
  return login(username, password)
}

export function fetchMe() {
  return api('/auth/me').then((data) => (data ? toUser(data) : null))
}

// ---------------- 检索与详情 ----------------

const SORTS = { newest: 0, score: 1, title: 2 }

export function searchPoems({ keyword, poet, genre, yearFrom, yearTo, sort, page, size }) {
  const query = queryString({ keyword, poetName: poet, genre, yearFrom, yearTo, orderBy: SORTS[sort], page, pageSize: size })
  return api(`/poems?${query}`).then(toPage)
}

export function listGenres() {
  return api('/genres').then((rows) => rows.map(toGenre))
}

export async function getPoem(id, user) {
  const [poem, comments] = await Promise.all([api(`/poems/${id}`), fetchAll(`/poems/${id}/comments`)])
  const detail = { ...toPoemDetail(poem), comments: comments.map(toComment), myRating: null, favorite: false, favoriteType: null }
  if (!user) return detail
  // 详情接口不含当前用户的评分和收藏状态，登录后另行查询；
  // 没有“是否已收藏”接口，只能在收藏列表里查找。查询失败按未登录展示。
  const [rating, favorites] = await Promise.all([
    api(`/poems/${id}/rating`).catch(() => null),
    fetchAll('/favorites').catch(() => null)
  ])
  detail.myRating = rating?.score ?? null
  const favorite = favorites?.find((item) => item.poemId === Number(id))
  detail.favorite = Boolean(favorite)
  detail.favoriteType = favorite?.favoriteType ?? null
  return detail
}

// ---------------- 收藏 / 评分 / 评论 ----------------

export async function listFavorites() {
  const rows = await fetchAll('/favorites')
  // 收藏接口不返回字数和评论数，卡片需要这两项，因此逐首补取详情
  const details = await Promise.all(rows.map((row) => api(`/poems/${row.poemId}`)))
  return rows.map((row, i) => ({ ...toPoem(row), word_count: details[i].wordCount, comment_count: details[i].commentCount }))
}

export function addFavorite(id, favoriteType) {
  return api(`/poems/${id}/favorite?${queryString({ favoriteType })}`, { method: 'POST' })
}

export function cancelFavorite(id) {
  return api(`/poems/${id}/favorite`, { method: 'DELETE' })
}

export function ratePoem(id, score) {
  return api(`/poems/${id}/rating?${queryString({ score })}`, { method: 'PUT' })
}

export function addComment(id, content) {
  return api(`/poems/${id}/comments`, { method: 'POST', body: JSON.stringify({ content }) })
}

export function deleteComment(id) {
  return api(`/comments/${id}`, { method: 'DELETE' })
}

// ---------------- 管理端 ----------------
// 后端没有 GET /admin/poems 和 GET /admin/genres：诗歌目录复用公开检索（因此只有已发布作品），流派用公开列表。
// 后端各类列表按 ID 升序返回，原页面是新增记录排最前，这里反转保持一致。

export function adminListPoems() {
  return fetchAll('/poems').then((rows) => rows.map((row) => ({ ...toPoem(row), publication_status: 'published' })))
}

export function adminListPoets() {
  return api('/admin/poets').then((rows) => rows.map(toPoet).reverse())
}

export function adminListGenres() {
  return listGenres().then((rows) => rows.reverse())
}

// 空字符串转成 null，避免把 '' 写进可空列
function post(path, data) {
  const body = Object.fromEntries(Object.entries(data).map(([key, value]) => [key, value === '' ? null : value]))
  return api(path, { method: 'POST', body: JSON.stringify(body) })
}

export function adminAddPoet(form) {
  return post('/admin/poets', { name: form.name, penName: form.penName, gender: form.gender, birthYear: form.birthYear, deathYear: form.deathYear, nationality: form.nationality, biography: form.biography })
}

export function adminAddGenre(form) {
  return post('/admin/genres', { name: form.genreName, description: form.description })
}

export function adminAddPoem(form) {
  return post('/admin/poems', { title: form.title, content: form.content, createYear: form.creationYear, form: form.poemForm, appreciation: form.appreciation, poetId: form.poetId })
}

export function adminSetPoemStatus(id, status) {
  return api(`/admin/poems/${id}/status?${queryString({ value: status })}`, { method: 'PUT' })
}
