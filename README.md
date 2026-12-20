# 诗歌信息检索与赏析管理系统

《数据库系统原理》大作业。数据库设计以 `docs/子任务1-3_需求与数据库设计.md` 为准；表结构、SQL、E-R 图、Django 服务端与报告素材均按该设计整理。

| 成员 | 分工概要 |
| --- | --- |
| 钱湘智（组长） | 需求分析、功能设计、数据库设计（E-R 图 / 关系模式 / 3NF / 物理设计），辅助前后端 |
| 李梓源 | 系统架构、服务端概要设计、SQL 定义与操作（增删改查 / 触发器 / 存储过程 / 事务）、Django 实现 |
| 石朋松 | Web 前端开发、Web 与数据库连接、SQL 调试 |

## 目录结构

```
database/
├── backend_django/                        # Django 5.2 服务端
│   ├── pyproject.toml / uv.lock           # uv 管理
│   ├── .env.example                       # 数据库配置示例(复制为 .env)
│   ├── manage.py
│   ├── poetry_backend/                    # 配置/入口
│   ├── api/                               # 视图、业务、原生 SQL
│   └── scripts/                           # 测试库初始化与 33 接口回归
├── data_expansion/                        # 现代诗歌扩充数据集(JSON、来源说明、采集与生成 SQL 脚本)
├── frontend/                              # Vue 3 + Vite 前端(取自 sps 分支, 已适配 Django 接口)
│   ├── package.json / pnpm-lock.yaml       # pnpm 管理
│   ├── vite.config.js                     # 开发服务器 5173, /api 代理到 8080
│   └── src/
│       ├── api.js                         # 请求封装 + 接口适配 + 字段转换
│       └── views/                         # 检索、详情、登录、收藏、管理
├── docs/
│   ├── 子任务1-3_需求与数据库设计.md      # 设计基准
│   ├── Django重构说明.md                  # 架构映射、契约与验证结果
│   ├── 重构计划_Django.md                 # 重构步骤记录
│   ├── 设计文档.md                        # 选题与小组分工
│   ├── 数据库大作业指导手册-应用系统设计与实现.md
│   ├── er/                                # E-R 图源文件、生成脚本和说明
│   └── 报告素材/                          # 需求、架构、数据库设计、SQL 素材
└── sql/
    ├── 01_create_database.sql             # 建库(不删除已有库)
    ├── 02_create_tables.sql               # 8 个核心实体 + 2 个联系表
    ├── 03_indexes.sql                     # 标题/正文两个 ngram 全文索引
    ├── 04_views.sql                       # 列表、详情、诗集目录视图
    ├── 05_triggers.sql                    # 删除保护、评分时间校验(4 个触发器)
    ├── 06_procedures.sql                  # 检索、注册、事务式诗集收录(4 个存储过程)
    ├── 07_seed_data.sql                   # 初始数据: 6 首现代诗(全篇) + 演示用户与互动
    ├── 08_expand_data.sql                 # 扩充数据: 原 13 首补全 + 70 诗人/22 诗集/12 流派/44 首诗(幂等)
    ├── 09_advanced_search.sql             # 多值包含/排除检索(独立安装)
    └── 01_poetry_schema_mysql.sql         # 01—03 的单文件合并版本
```

## 设计约定

- MySQL 8.0.16+、InnoDB、`utf8mb4_0900_ai_ci`。
- 核心关系模式：`poet`、`poetry_collection`、`poem`、`genre`、`app_user`、`poem_rating`、`poem_comment`、`poem_favorite`、`poem_genre`、`collection_poem`。
- `poem.word_count` 不作为表字段保存；视图和检索结果用 `CHAR_LENGTH(content)` 派生。
- 诗歌通过 `publication_status` 下架；基础记录及互动记录的删除受外键限制（RESTRICT），多对多联系随对应实体删除。
- 用户角色为 `user/admin`，账户状态为 `active/disabled`；管理员账户通过停用保留，不物理删除；密码字段仅保存哈希。
- 数据库排序规则使用户名和邮箱按不区分大小写方式比较；ISBN 写入前移除连字符，并将末位 `x` 统一为大写 `X`。
- `poem_comment.like_count` 是导入或统计值，不表示逐用户点赞关系。
- `sp_search_poems_advanced` 为关键词、诗人、流派、年份、诗集筛选提供多值包含/排除；关键词在标题或正文中按子串匹配。首页和 `GET /api/poems` 均使用此过程。
- 高级检索中，同一筛选项的多个包含值按 OR 匹配，多个排除值按“任一命中即排除”处理；诗人 ID 与姓名是同一筛选项的两种匹配方式。关键词、诗人、流派、年份、诗集之间按 AND 组合。多值参数传 JSON 数组，`NULL` 或空数组表示不筛选；`p_year_from` 和 `p_year_to` 仍是可选的单个范围边界。

## 初始化数据库

在 MySQL 客户端依次执行 `sql/01_create_database.sql` 至 `sql/08_expand_data.sql`，再执行 `sql/09_advanced_search.sql`。若只需创建数据库和结构，可执行 `01`、`02`、`03`；`01_poetry_schema_mysql.sql` 是这三步的合并版本，不要与前三个脚本重复执行。已有数据库只需单独执行 `09_advanced_search.sql` 即可安装高级检索过程。

`07` 与 `08` 合起来是现代诗歌的完整演示数据：原有 19 首现代诗（正文均为完整篇目）+ 扩充的 70 位诗人、22 部诗集、12 个流派、44 首诗（中国公版现代诗 6 首 + 外国公版诗 38 首，外国诗正文为中文译文）及相应流派归属与诗集收录关系，共 88 位诗人、63 首诗、17 个流派、26 部诗集。`08` 可重复执行（按名称/标题判重，幂等）；`07` 是初始种子脚本，需在新建库上执行。扩充数据的来源、字段说明与生成脚本见 `data_expansion/`。

```bash
mysql -u root -p --default-character-set=utf8mb4 < sql/01_create_database.sql
# ... 依次到 08
```

注意：

- 初始化脚本**不会删除已有数据库**；本地重建前需手动执行 `DROP DATABASE poetry_db;`；
- 中文 Windows 命令行默认 GBK，务必带 `--default-character-set=utf8mb4`；
- PowerShell 不支持 `<` 重定向，请用 cmd 或 Git Bash；
- 报告素材中提供的是设计说明和 SQL 参考；实测记录见 `docs/报告素材/04-SQL与运行结果.md` 第 4 节。

## 后端启动

服务端使用 Django 5.2 + PyMySQL，数据库访问全部是手写原生 SQL，不使用 Django ORM / models / migrations。

```bash
cd backend_django
uv sync

# 1) 创建本地配置（.env 已被 gitignore，不会提交）
cp .env.example .env
#    编辑 .env，至少填写 DB_PASSWORD；也可以直接用系统环境变量 DB_PASSWORD

# 2) 启动
uv run python manage.py runserver 8080
```

不需要执行 `python manage.py migrate`。详细说明（目录结构、分层映射、已知边界差异）见 [backend_django/README.md](backend_django/README.md)。

种子账户（执行 07 后生效）：`admin/admin123`（管理员）、`reader1/reader123`、`reader2/reader123`。

已实现 33 个接口（统一返回 `{code, message, data}`）：

| 接口 | 说明 | 数据库端 |
| --- | --- | --- |
| `GET /api/poems` | 组合检索（仅已发布），参数见下文 | `sp_search_poems_advanced` 返回总数和当页记录，批量补齐评论数和收藏数 |
| `GET /api/poems/fulltext?keyword=` | 中文全文检索(按相关度排序) | 存储过程 sp_fulltext_search_poems |
| `GET /api/poems/{id}` | 诗歌详情(派生字数/作者/流派/诗集/统计) | 视图 v_poem_detail |
| `GET /api/genres` | 流派列表 | genre 表 |
| `POST /api/auth/register` | 注册, JSON: `{username, password, email}`(邮箱必填) | 存储过程 sp_register_user(OUT 回填ID) |
| `POST /api/auth/login` | 登录, 成功后 Set-Cookie | BCrypt 校验 + app_user 表 |
| `GET /api/auth/me` | 当前登录用户(未登录 data=null) | 签名 Cookie 会话 |
| `POST /api/auth/logout` | 登出 | 签名 Cookie 会话 |
| `POST/DELETE /api/poems/{id}/favorite` | 收藏/取消(需登录) | poem_favorite, UNIQUE 防重 |
| `GET /api/favorites?page=&pageSize=` | 我的收藏(需登录, 只显示已发布作品) | poem_favorite JOIN poem/poet |
| `PUT /api/poems/{id}/rating?score=` | 评分/改分(需登录), data=created/updated | ON DUPLICATE KEY UPDATE 覆盖写, CHECK(1-5) |
| `GET /api/poems/{id}/rating` | 我的评分(需登录) | poem_rating |
| `DELETE /api/poems/{id}/rating` | 取消评分(需登录) | poem_rating |
| `GET /api/poems/{id}/comments?page=&pageSize=` | 评论列表(公开, 按时间倒序) | poem_comment JOIN app_user |
| `POST /api/poems/{id}/comments` | 发表评论(需登录), JSON: {content} | poem_comment, 自增主键回填 |
| `PUT /api/comments/{id}` | 修改自己的评论(需登录) | 属主校验, 非属主 403 |
| `DELETE /api/comments/{id}` | 删除评论(需登录, 属主或管理员) | 属主/角色校验 |
| `GET/POST/PUT/DELETE /api/admin/poets` | 诗人管理(需管理员) | poet; 删除有作品者被触发器拦截 |
| `POST/PUT/DELETE /api/admin/poems` | 诗歌管理(需管理员); 物理删除受 RESTRICT 保护 | poem |
| `PUT /api/admin/poems/{id}/status?value=` | 下架/恢复(需管理员, published/withdrawn) | publication_status 状态变更 |
| `GET/POST/PUT/DELETE /api/admin/collections` | 诗集管理(需管理员), 新建调事务存储过程 | poetry_collection / sp_add_collection_with_poems |
| `POST/PUT/DELETE /api/admin/genres` | 流派管理(需管理员) | genre, UNIQUE 防重名 |

### 高级检索

在首页输入 `康桥、雨巷` 可以同时查找两首诗。展开「排除条件」，在「排除年份」填 `1927` 后应用筛选，只保留《再别康桥》。支持顿号或英文逗号分隔，中文逗号按原文匹配。诗人栏支持姓名和 `#编号` 混用。

接口沿用原单值参数，多值可以重复传同名参数，例如 `GET /api/poems?keyword=康桥&keyword=雨巷&excludedYear=1927`。Django 将多值转为存储过程要求的 JSON 数组。

| 筛选项 | 包含 | 排除 |
| --- | --- | --- |
| 标题或正文 | `keyword` | `excludedKeyword` |
| 诗人姓名 | `poetName` | `excludedPoetName` |
| 诗人编号 | `poetId` | `excludedPoetId` |
| 流派 | `genre` | `excludedGenre` |
| 创作年份 | `year` | `excludedYear` |
| 诗集名称 | `collectionName` | `excludedCollectionName` |

单值参数 `yearFrom` 和 `yearTo` 指定闭区间，与指定年份同时生效。`orderBy` 为 0（最新收录）、1（评分优先）或 2（标题升序）。`page` 从 1 开始，`pageSize` 默认 10，最大 50。

## 前端启动

前端沿用 `sps` 分支的 Vue 3 + Vue Router + Vite 实现（pnpm 管理），现直接调用 Django 接口：登录状态由 `JSESSIONID` Cookie 维护，`frontend/src/api.js` 统一解包 `{code, message, data}`，并把接口的 camelCase 字段转换成页面使用的 snake_case。

```bash
cd frontend
pnpm install
pnpm dev
```

访问 `http://localhost:5173`。开发服务器把 `/api` 代理到 `http://localhost:8080`，因此要先按上一节启动 Django 服务端。

前端还有以下已知限制（后端暂无对应接口或能力）：

- 首页暂未提供时期、体裁筛选；
- 管理端诗歌目录取自公开检索，只列出已发布作品，下架后刷新即不可见；新增诗歌时不能关联流派；
- 登录只支持用户名，不支持邮箱。

## 测试

回归测试使用独立的 `poetry_db_test`，不会污染 `poetry_db`：

```bash
cd backend_django
export DB_PASSWORD='你的密码'

bash scripts/init_test_db.sh
DB_NAME=poetry_db_test uv run python scripts/smoke_test.py
```

当前回归结果：**341/341 项断言通过**（MySQL 8.0.46）。

## 开发约定

- **所有数据库数据定义和数据操作一律手写原生 SQL**（课程要求）：DDL 在 `sql/`，DML 在 `backend_django/api/repositories/`；不使用 Django models、QuerySet、`filter()` 或 migrations；
- 表名 `app_user` 等与关键字相近的标识符统一使用反引号或明确命名；
- 密码只存哈希（BCrypt），配置外置（`.env` 或环境变量，密码不进 git）；
- Git：`main` 保持可运行版本，各人在自己的分支开发，合并前自测通过。

## 相关文档

- [子任务 1—3：需求与数据库设计](docs/子任务1-3_需求与数据库设计.md)
- [Django 重构说明（架构映射、契约与验证结果）](docs/Django重构说明.md)
- [Django 重构计划](docs/重构计划_Django.md)
- [Django 服务端 README](backend_django/README.md)
- [数据库设计对齐修改说明（含后续修订）](docs/修改说明_数据库设计对齐.md)
- [E-R 图说明](docs/er/ER图说明.md)
- [报告素材索引](docs/报告素材/README.md)
