# 前端重构规划：sps 前端适配 django-rewrite 后端

## 1. 目标与范围

### 1.1 目标

把 `sps` 分支中的 Vue 3 前端迁移到 `django-rewrite` 主线，使其能够直接调用当前 Django 后端，同时尽量保持现有前端的视觉、布局、样式、页面模板结构和技术栈不变。

### 1.2 范围

本次只做前端适配，包含：

- 从 `sps` 分支引入现有 `frontend/`；
- 改造 API 调用层，适配 Django 的 Cookie 会话和统一响应结构；
- 调整检索、详情、收藏、评分、评论、登录注册、管理端页面的接口调用；
- 删除最终数据库设计中已不存在的字段和筛选条件；
- 修复因后端能力差异导致的少量页面逻辑问题。

本次默认不做：

- 不新增后端 API 接口；
- 不修改 Django 后端业务逻辑；
- 不更换 Vue 3、Vite、Vue Router、pnpm 技术栈；
- 不重做视觉设计、整体布局和样式；
- 不新增页面、组件库、TypeScript 或状态管理库；
- 不实现 `sps` 前端原本就没有的功能（如诗集管理、编辑/删除、个人资料等）。

> 如果后续需要完整的管理端列表、诗歌流派关联、诗集管理，需要单独增加后端接口，不在本次最小改造范围内。

## 2. 现状与主要差异

### 2.1 当前状态

- `sps` 分支有完整的 Vue 3 前端；
- `django-rewrite` 分支只有 Django 后端，没有前端；
- `sps` 前端原本配套的是同分支下的简化版 Spring Boot 后端，不能直接调用 Django 后端。

### 2.2 主要差异

| 方面 | sps 前端当前约定 | django-rewrite 后端约定 |
| --- | --- | --- |
| 认证 | `localStorage` 保存 token，请求头 `Authorization: Bearer ...` | 登录后下发 `JSESSIONID` Cookie，请求自动携带 Cookie |
| 登录字段 | `{account, password}` | `{username, password}` |
| 注册 | 后端自动登录并返回 token | 只注册并返回用户信息，不自动登录 |
| 响应结构 | 直接返回业务数据 | 统一 `{code, message, data}` |
| 业务错误 | 主要依赖 HTTP 状态码 | 业务错误可能是 HTTP 200 + `code=400/404/403` |
| 检索参数 | `sort`、`size` | `orderBy`、`pageSize` |
| 检索返回 | `{items, total, pages, page}` | `{total, page, pageSize, list}` |
| 字段命名 | snake_case，如 `poem_id`、`poet_name` | camelCase，如 `poemId`、`poetName` |
| 诗歌详情 | 内嵌评论、我的评分、收藏状态 | 详情、评论、评分、收藏分属不同接口 |
| 评分 | `PUT` + JSON `{score}` | `PUT` + Query 参数 `score` |
| 收藏 | `PUT` + JSON `{favoriteType}` | `POST` + Query 参数 `favoriteType` |
| 我的收藏 | `GET /api/me/favorites` 返回数组 | `GET /api/favorites` 返回分页对象 |
| 诗人字段 | 含 `dynasty` | 已删除 `dynasty` |
| 流派字段 | `genreName` | `name` |
| 诗歌字段 | `creationYear`、`poemForm` | `createYear`、`form` |
| 诗歌状态 | `PATCH` + JSON `{status}` | `PUT` + Query 参数 `value` |
| 管理端列表 | 有 `/admin/poems`、`/admin/genres` 的 GET | 没有 `GET /api/admin/poems`、`GET /api/admin/genres` |
| 诗歌流派关联 | 新增诗歌时可传 `genreIds` | 新增诗歌接口不接收 `genreIds` |

## 3. 重构原则

1. **技术栈不变**：继续使用 Vue 3、Vue Router、Vite、pnpm，不引入新依赖。
2. **视觉不变**：保留 `index.html`、`App.vue` 模板、`style.css`、现有 class 名称、页面布局和响应式结构。
3. **页面结构不变**：保留现有 5 个路由和 5 个页面组件，不拆分新页面，不改变导航和整体信息架构。
4. **模板尽量不动**：字段转换集中在 API 适配层，继续向模板提供原来的 snake_case 字段，避免大范围修改模板。
5. **只改必要逻辑**：认证、请求封装、接口路径、请求方法、参数名、分页字段、少量因后端能力差异导致的页面逻辑。
6. **不新增后端接口**：优先使用现有公开接口和管理端接口完成页面；无法支持的功能在页面中移除或降级，而不是修改后端。

## 4. 目标结构

建议在 `frontend/src/` 下保持现有结构，只重写 `api.js`，不新增目录层级：

```text
frontend/src/
├── main.js                 # 路由配置基本不变
├── App.vue                 # 模板和样式不变，只增加会话恢复逻辑
├── api.js                  # 重点改造：请求封装 + 接口适配 + 字段转换
├── components/
│   └── PoemCard.vue        # 模板基本不变，仅处理缺失字段
└── views/
    ├── HomeView.vue        # 改 API 调用和筛选参数，保留布局
    ├── PoemView.vue        # 改详情聚合和互动调用，保留模板
    ├── LoginView.vue       # 改登录/注册请求体和登录后处理
    ├── FavoritesView.vue   # 改收藏列表接口
    └── AdminView.vue       # 改管理端接口和字段，保留布局
```

## 5. API 适配层设计

### 5.1 请求封装

将 `api.js` 中的 `fetch` 封装改为：

- 基础地址仍使用 `VITE_API_BASE`，默认 `/api`；
- 所有请求带 `credentials: 'include'`；
- 不再读取 `localStorage` 中的 token，不再添加 `Authorization` 头；
- 自动解析统一响应 `{code, message, data}`；
- `code !== 200` 时抛出带 `message` 的错误；
- HTTP 401 时清理本地用户缓存；
- 保留现有 `api()`、`queryString()` 的使用方式，减少页面改动。

示意：

```js
export async function api(path, options = {}) {
  const response = await fetch(`${API_BASE}${path}`, {
    ...options,
    credentials: 'include',
    headers: {
      ...(options.body ? { 'Content-Type': 'application/json' } : {}),
      ...options.headers
    }
  })

  const payload = response.status === 204 ? null : await response.json().catch(() => ({}))

  if (!response.ok) {
    if (response.status === 401) clearSession()
    throw new Error(payload?.message || `请求失败（${response.status}）`)
  }
  if (payload && payload.code !== undefined && payload.code !== 200) {
    throw new Error(payload.message || `请求失败（${payload.code}）`)
  }
  return payload ? payload.data : null
}
```

### 5.2 会话处理

- 登录成功后，把返回的用户信息保存到 `localStorage`，仅用于界面显示和路由守卫；
- 不再保存 token；
- `App.vue` 挂载时调用 `GET /api/auth/me` 校正本地缓存，处理 Cookie 过期或服务端会话失效；
- 退出登录时调用 `POST /api/auth/logout`，再清理本地缓存；
- 路由守卫保持现有逻辑，仍依据本地用户缓存判断是否登录和管理员身份，但实际权限由后端校验。

### 5.3 字段转换策略

为了让现有模板基本不动，适配层把 Django 的 camelCase 字段转换成前端当前使用的 snake_case 字段。

例如：

```text
poemId       → poem_id
poetName     → poet_name
createYear   → creation_year
form         → poem_form
wordCount    → word_count
avgScore     → avg_score
ratingCount  → rating_count
commentCount → comment_count
favoriteCount→ favorite_count
```

分页转换：

```text
Django: { total, page, pageSize, list }
前端:  { total, page, pages, items }
```

其中：

```js
pages = Math.ceil(total / pageSize)
```

## 6. 接口映射

### 6.1 认证

| 功能 | Django 接口 | 前端适配 |
| --- | --- | --- |
| 登录 | `POST /api/auth/login`，Body `{username, password}` | 把表单的 `account` 作为 `username` 发送 |
| 注册 | `POST /api/auth/register`，Body `{username, email, password}` | 注册成功后调用登录接口，再保存用户信息，保持原有“注册后直接进入”的体验 |
| 当前用户 | `GET /api/auth/me` | 返回用户信息或 `null` |
| 登出 | `POST /api/auth/logout` | 清理本地缓存 |

### 6.2 公开检索

| 功能 | Django 接口 | 前端适配 |
| --- | --- | --- |
| 诗歌列表 | `GET /api/poems` | 参数映射：`poet → poetName`、`sort → orderBy`、`size → pageSize` |
| 诗歌详情 | `GET /api/poems/{id}` | 转换为旧详情结构 |
| 全文检索 | `GET /api/poems/fulltext?keyword=` | 当前前端未使用，可暂不接入 |
| 流派列表 | `GET /api/genres` | 用于首页筛选和管理端流派列表 |

检索参数映射：

| 前端参数 | Django 参数 | 说明 |
| --- | --- | --- |
| `keyword` | `keyword` | 保持 |
| `poet` | `poetName` | 改名 |
| `genre` | `genre` | 保持 |
| `yearFrom` | `yearFrom` | 保持 |
| `yearTo` | `yearTo` | 保持 |
| `sort` | `orderBy` | `newest→0`、`score→1`、`title→2` |
| `page` | `page` | 保持 |
| `size` | `pageSize` | 改名，后端最大 50 |
| `dynasty` | 不支持 | 删除 |
| `collection` | 不支持 | 删除 |
| `form` | 不支持 | 删除 |

### 6.3 详情聚合

Django 的详情接口不直接返回评论、我的评分和收藏状态，因此详情页适配函数需要组合请求：

```text
GET /api/poems/{id}
GET /api/poems/{id}/comments?page=1&pageSize=50
GET /api/poems/{id}/rating          （仅登录用户）
GET /api/favorites?page=1&pageSize=50 （仅登录用户，用于判断当前诗歌收藏状态）
```

最终合并成旧详情结构：

```text
{
  poem_id, title, content, creation_year, poem_form,
  appreciation, poet_id, poet_name, pen_name,
  birth_year, death_year, nationality, genres,
  word_count, avg_score, comment_count, favorite_count,
  comments: [{ comment_id, username, content, created_at, like_count }],
  myRating,
  favorite,
  favoriteType
}
```

注意：

- Django 详情接口原先没有返回 `rating_count`（实施时已让详情查询补取该列，见 13.3）；
- Django 详情接口原先没有返回 `nationality`（同上，见 13.3）；
- 评论列表不返回 `user_id`，删除按钮的属主判断改为比较 `username` 与当前登录用户名。

### 6.4 收藏、评分、评论

| 功能 | 旧前端调用 | Django 调用 |
| --- | --- | --- |
| 收藏 | `PUT /api/poems/{id}/favorite`，JSON `{favoriteType}` | `POST /api/poems/{id}/favorite?favoriteType=...` |
| 取消收藏 | `DELETE /api/poems/{id}/favorite` | 相同路径，携带 Cookie |
| 我的收藏 | `GET /api/me/favorites` | `GET /api/favorites?page=1&pageSize=50` |
| 评分 | `PUT /api/poems/{id}/rating`，JSON `{score}` | `PUT /api/poems/{id}/rating?score=...` |
| 我的评分 | 无 | `GET /api/poems/{id}/rating` |
| 取消评分 | 无 | `DELETE /api/poems/{id}/rating` |
| 评论列表 | 详情内嵌 | `GET /api/poems/{id}/comments` |
| 发表评论 | `POST /api/poems/{id}/comments`，JSON `{content}` | 相同 |
| 删除评论 | `DELETE /api/comments/{id}` | 相同路径，携带 Cookie |

### 6.5 管理端

| 功能 | Django 接口 | 前端适配 |
| --- | --- | --- |
| 诗人列表 | `GET /api/admin/poets` | 转换为旧字段结构 |
| 新增诗人 | `POST /api/admin/poets` | Body 使用 `name/penName/gender/birthYear/deathYear/nationality/biography`，删除 `dynasty` |
| 流派列表 | 使用公开的 `GET /api/genres` | 后端没有 `GET /api/admin/genres` |
| 新增流派 | `POST /api/admin/genres` | `genreName → name` |
| 诗歌列表 | 使用公开的 `GET /api/poems` | 后端没有 `GET /api/admin/poems`，只能显示已发布诗歌 |
| 新增诗歌 | `POST /api/admin/poems` | `creationYear → createYear`、`poemForm → form`；删除 `genreIds` |
| 下架/恢复 | `PUT /api/admin/poems/{id}/status?value=...` | 由 `PATCH + JSON` 改为 `PUT + Query` |

管理端限制：

- 新增诗歌接口不支持传 `genreIds`，因此诗歌表单中的“所属流派”复选框需要移除或禁用；
- 没有管理端诗歌列表 GET 接口，诗歌目录只能复用公开检索，只显示已发布作品；
- 没有管理端流派列表 GET 接口，改用公开流派列表；
- 下架后的诗歌在刷新后不会出现在公开列表中，当前页面可先本地更新状态，刷新后消失属于已知限制；
- 诗集管理、编辑、删除等原本就没有的页面不在本次范围内。

## 7. 文件级改造清单

| 文件 | 改造程度 | 具体内容 |
| --- | --- | --- |
| `frontend/src/api.js` | 重写 | Cookie 请求、统一响应解包、错误处理、接口适配、字段转换、分页转换 |
| `frontend/src/App.vue` | 小改 | 增加启动时 `/api/auth/me` 会话恢复；模板和样式不变 |
| `frontend/src/views/HomeView.vue` | 中改 | 改用适配函数；删除 `dynasty`、`collection`、`form` 筛选；保留布局和卡片结构 |
| `frontend/src/views/PoemView.vue` | 中改 | 详情聚合请求；评分/收藏/评论调用适配；删除按钮属主判断改为用户名比较；模板基本不变 |
| `frontend/src/views/LoginView.vue` | 小改 | 登录字段改为 `username`；注册成功后自动登录；模板不变 |
| `frontend/src/views/FavoritesView.vue` | 小改 | 改用 `/api/favorites` 分页接口并转换为数组；模板不变 |
| `frontend/src/views/AdminView.vue` | 中改 | 删除 `dynasty`；流派字段改名；诗歌创建字段适配；状态接口改为 PUT；诗歌列表改用公开接口；模板结构保留 |
| `frontend/src/components/PoemCard.vue` | 小改 | `dynasty` 展示改为创作年份或“年代未详”；其余模板和样式不变 |
| `frontend/src/main.js` | 不变 | 路由和守卫保持 |
| `frontend/src/style.css` | 不变 | 不改视觉样式 |
| `frontend/index.html` | 不变 | 不改入口 |
| `frontend/vite.config.js` | 不变 | 继续使用 5173 端口和 `/api` 代理 |
| `frontend/package.json` | 不变 | 不新增依赖 |

## 8. 实施步骤

### 阶段 0：准备分支和前端代码

1. 从 `django-rewrite` 新建前端适配分支，例如 `frontend-django`；
2. 只从 `sps` 分支取出 `frontend/`，不要合并 `sps` 的 Spring Boot 后端和旧 SQL；
3. 执行 `pnpm install`，确认当前前端可以独立构建；
4. 保存改造前的页面截图，作为视觉回归基线。

### 阶段 1：请求封装和认证

1. 重写 `api.js` 的请求封装；
2. 改造登录、注册、退出、`me`；
3. 修改 `App.vue` 的会话恢复；
4. 验证：
   - `reader1/reader123` 登录；
   - 刷新页面后仍保持登录；
   - 退出后清理本地状态；
   - 未登录访问收藏页跳转登录页。

### 阶段 2：公开页面

1. 改造首页检索参数和分页转换；
2. 删除不支持的筛选条件；
3. 改造详情页聚合请求；
4. 验证：
   - 关键词、诗人、流派、年份筛选；
   - 排序和分页；
   - 详情正文、赏析、流派、评论；
   - 未登录访问详情正常。

### 阶段 3：互动功能

1. 改造收藏、评分、评论调用；
2. 处理登录状态和错误提示；
3. 验证：
   - 收藏/取消收藏；
   - 评分/改分；
   - 发表/删除评论；
   - 未登录操作跳转登录页；
   - 操作后数据库数据正确变化。

### 阶段 4：管理端

1. 改造诗人、流派、诗歌列表和新增；
2. 删除 `dynasty` 和流派关联复选框；
3. 改造下架/恢复调用；
4. 验证：
   - 管理员登录；
   - 新增诗人/流派/诗歌；
   - 下架/恢复；
   - 普通用户无法进入管理页。

### 阶段 5：收尾和回归

1. `pnpm build` 通过；
2. 桌面端和移动端布局检查；
3. 与改造前截图对比，确认视觉和页面结构未被破坏；
4. 使用测试库验证写操作，避免污染演示数据；
5. 整理已知限制，不在本次范围内的问题记录到后续任务。

## 9. 测试与验收

### 9.1 功能测试

使用 Apifox 或浏览器配合测试库验证：

- 登录、注册、退出、会话恢复；
- 首页组合检索、排序、分页；
- 诗歌详情、评论列表；
- 收藏、取消收藏、我的收藏；
- 评分、改分；
- 发表评论、删除自己的评论；
- 管理员新增诗人、流派、诗歌；
- 诗歌下架/恢复；
- 未登录、普通用户、管理员三种权限边界。

### 9.2 视觉回归

- 对比首页、详情页、登录页、收藏页、管理页改造前后截图；
- 确认整体布局、卡片、间距、颜色、响应式断点没有变化；
- 确认仅删除了后端不支持的筛选项和字段，没有新增视觉元素。

### 9.3 构建检查

```bash
cd frontend
pnpm install
pnpm build
```

### 9.4 后端回归

前端改造不影响后端，但仍建议运行现有 Django 回归：

```bash
cd backend_django
set -a
source .env
set +a
bash scripts/init_test_db.sh
DB_NAME=poetry_db_test uv run python scripts/smoke_test.py
```

## 10. 风险与已知限制

| 风险/限制 | 影响 | 处理方式 |
| --- | --- | --- |
| 没有 `/api/catalog/options` | 首页无法动态获取时期、诗集、体裁选项 | 删除对应筛选项，只保留诗人、流派、年份 |
| 没有 `GET /api/admin/poems` | 管理端看不到完整诗歌目录，尤其看不到已下架诗歌 | 暂用公开检索；完整管理需后续增加后端接口 |
| 没有 `GET /api/admin/genres` | 管理端流派列表无专用接口 | 使用公开 `/api/genres` |
| 新增诗歌不支持 `genreIds` | 无法在新增诗歌时关联流派 | 移除或禁用流派复选框 |
| 详情缺少 `rating_count` | 无法显示评分人数 | 后端详情查询已补取该列，详情页恢复显示（见 13.3） |
| 详情缺少 `nationality`、`collections` | 国籍、收录诗集显示不出来 | 后端详情查询已补取这两列，详情页恢复显示（见 13.3） |
| 评论列表没有 `user_id` | 无法直接按 ID 判断评论属主 | 改为比较 `username` |
| 业务错误可能是 HTTP 200 | 前端只看 HTTP 状态会误判成功 | 请求封装必须检查 `code` |
| Cookie 会话 | 不能再用 token 请求头 | 全部改为 `credentials: 'include'` |
| 前端字段转换集中在适配层 | 适配层代码增多 | 用映射函数和分页转换函数集中处理，避免模板改动 |

## 11. 验收标准

- [ ] `frontend/` 已从 `sps` 引入，`pnpm install && pnpm build` 通过；
- [ ] 登录、退出、刷新后会话恢复正常；
- [ ] 首页检索、排序、分页正常；
- [ ] 详情页正文、赏析、评论、评分、收藏正常；
- [ ] 收藏、评分、评论写操作正确落库；
- [ ] 管理端新增诗人、流派、诗歌和下架/恢复正常；
- [ ] 未登录、普通用户、管理员权限表现正确；
- [ ] 未新增后端接口；后端只在详情查询中补取 3 列（见 13.3）；
- [ ] 视觉、布局、样式、页面模板结构与改造前基本一致；
- [ ] 已知限制已记录，未在页面中保留会误导用户的不可用控件。

## 12. 后续可选项

以下不在本次最小改造范围内，后续如需要可单独安排：

1. 增加管理端诗歌列表接口，支持查看已下架诗歌；
2. 增加诗歌-流派关联接口，支持新增/编辑诗歌时选择流派；
3. 增加诗集管理页面；
4. 增加个人资料修改、管理员用户状态/角色维护；
5. 将 `09_advanced_search.sql` 的高级检索接入 API 和前端；
6. 将 `sps` 的旧 Spring Boot 后端和旧 SQL 从主线中彻底移除或归档。

## 13. 实施记录（2026-12-19）

已在 `django-rewrite` 分支完成，`sps` 分支未改动；后端未新增接口，只在详情查询中补取了 3 列（见 13.3）。`style.css`、`index.html`、`main.js`、`vite.config.js`、`package.json` 未改（构建产物的 CSS 哈希与改造前一致）。

### 13.1 与规划的差异

实现中发现规划未覆盖的后端差异，处理如下：

| 差异 | 处理 |
| --- | --- |
| `GET /api/favorites` 不返回字数和评论数，卡片缺指标 | `listFavorites()` 逐首补取详情补全；卡片显示与改造前一致 |
| 详情接口不返回 `nationality`、`rating_count`、`collections` | 初版先从模板移除这三处；经确认后改为后端补取 3 列并恢复原显示（见 13.3） |
| 后端评论上限 1000 字，文本域 `maxlength` 为 2000 | 改为 1000 |
| Django 登录只按用户名匹配，不支持邮箱 | 登录框标签改为“用户名” |
| 后端新增诗人时性别留空默认存“男” | 性别输入框加占位提示“留空默认为男” |
| 后端各类列表按 ID 升序返回，原页面为新增在前 | 适配层反转顺序，保持原显示 |
| 页面停留期间会话过期（Cookie 30 分钟） | 详情页监听登录状态变化并重新加载；评分/收藏/评论失败时就地显示后端提示（原实现无任何提示） |
| 下架后重新加载会从目录消失 | 先就地更新状态，可立即恢复；刷新后仍受第 10 节限制 |

分页数据（评论、收藏）通过逐页请求取完，避免超过 50 条时“是否已收藏”判断失效。

### 13.2 验证结果

- `pnpm build` 通过；
- 使用独立测试库 `poetry_db_test` 启动 Django 与 Vite，浏览器实测通过：首页关键词/诗人/流派/年份筛选、三种排序、翻页；未登录、错误密码、登录、注册后自动登录、刷新保持会话、本地缓存伪造后按服务端校正、退出；详情页评分回显与改分、收藏/取消收藏、发表/删除评论（确认与取消）、重复收藏的错误提示；收藏页卡片；未登录访问收藏页跳登录、普通用户访问管理页跳首页、伪造管理员角色时显示“需要管理员权限”；管理端新增诗人/流派/诗歌、重名流派报错、下架/恢复；
- 上述写操作已逐一核对测试库落库结果；
- 桌面端 1280 宽与移动端 390 宽截图检查，布局与原设计一致。

### 13.3 追加：详情页恢复国籍、评分人数、收录诗集

初版按“不改后端”把这三处从详情页移除了。这三项其实都在 `v_poem_detail` 视图里，只是详情查询没有取，因此改为后端补取，没有新增接口：

- `backend_django/api/repositories/poem_repo.py`：`get_poem_detail` 的 SELECT 增加 `nationality`、`collections`、`rating_count AS ratingCount`；
- `backend_django/scripts/smoke_test.py`：`PoemDetail 字段` 集合同步更新，并新增断言——三个字段与视图逐项一致、对“既有评分又收录诗集”的诗歌三个字段非空；回归结果由 289/289 变为 296/296；
- `frontend/src/api.js`：详情字段映射增加 `nationality`、`collections`（`ratingCount → rating_count` 原本就在列表映射里）；
- `frontend/src/views/PoemView.vue`：作者行的 `〔国籍〕`、星级下方的“N 人评分”、侧栏的“收录诗集”三处恢复为 `sps` 原样；
- 同步更新 `docs/Django重构说明.md` 的详情字段清单和两个 README。

浏览器实测：《再别康桥》显示“〔中国〕徐志摩 · 云中鹤”“1 人评分”“收录诗集 新月诗选”；《雨巷》未收录于诗集，显示“暂无”；登录后给《雨巷》打分，评分人数由 1 实时变为 2。
