const API_BASE = import.meta.env.VITE_API_BASE || '/api'

export function currentUser() {
  const raw = localStorage.getItem('poetry_user')
  try { return raw ? JSON.parse(raw) : null } catch { return null }
}

export function saveSession(data) {
  localStorage.setItem('poetry_token', data.token)
  localStorage.setItem('poetry_user', JSON.stringify(data))
  window.dispatchEvent(new Event('auth-changed'))
}

export function clearSession() {
  localStorage.removeItem('poetry_token')
  localStorage.removeItem('poetry_user')
  window.dispatchEvent(new Event('auth-changed'))
}

export async function api(path, options = {}) {
  const token = localStorage.getItem('poetry_token')
  const headers = { ...(options.body ? { 'Content-Type': 'application/json' } : {}), ...options.headers }
  if (token) headers.Authorization = `Bearer ${token}`
  const response = await fetch(`${API_BASE}${path}`, { ...options, headers })
  const data = response.status === 204 ? null : await response.json().catch(() => ({}))
  if (!response.ok) {
    if (response.status === 401) clearSession()
    throw new Error(data.message || `请求失败（${response.status}）`)
  }
  return data
}

export function queryString(params) {
  const query = new URLSearchParams()
  Object.entries(params).forEach(([key, value]) => {
    if (value !== '' && value !== null && value !== undefined) query.set(key, value)
  })
  return query.toString()
}
