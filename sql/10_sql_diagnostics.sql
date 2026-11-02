-- 10_sql_diagnostics.sql - 石朋松：联调与答辩用 SQL 检查
-- 本脚本只读，不修改业务数据。每段均可在 MySQL Workbench 中单独执行。
USE poetry_db;
SET NAMES utf8mb4;

-- 1. 核对基础表、视图、过程和触发器是否齐全。
SELECT table_name, table_type
FROM information_schema.tables
WHERE table_schema = 'poetry_db'
ORDER BY table_type, table_name;

SELECT routine_name, routine_type
FROM information_schema.routines
WHERE routine_schema = 'poetry_db'
ORDER BY routine_name;

SELECT trigger_name, event_manipulation, event_object_table
FROM information_schema.triggers
WHERE trigger_schema = 'poetry_db'
ORDER BY trigger_name;

-- 2. 检查演示数据规模以及不应出现的孤儿记录。
SELECT
  (SELECT COUNT(*) FROM poet) AS poet_count,
  (SELECT COUNT(*) FROM poem) AS poem_count,
  (SELECT COUNT(*) FROM app_user) AS user_count,
  (SELECT COUNT(*) FROM poem_comment) AS comment_count;

SELECT p.poem_id, p.title
FROM poem AS p
LEFT JOIN poet AS pt ON pt.poet_id = p.poet_id
WHERE pt.poet_id IS NULL;

-- 3. 检查派生字数、聚合评分和详情视图。
SELECT poem_id, title, word_count, avg_score, rating_count,
       comment_count, favorite_count
FROM v_poem_brief
ORDER BY poem_id;

SELECT poem_id, title, genres, collections
FROM v_poem_detail
ORDER BY poem_id;

-- 4. 检查组合检索结果集与分页过程。
CALL sp_search_poems(NULL, NULL, NULL, '近现代', 1900, 2000,
                     NULL, 1, 1, 10);

-- 5. 查看组合检索的索引使用情况。EXPLAIN ANALYZE 需 MySQL 8.0.18+。
EXPLAIN
SELECT p.poem_id, p.title, pt.name
FROM poem AS p
JOIN poet AS pt ON pt.poet_id = p.poet_id
WHERE p.publication_status = 'published'
  AND pt.dynasty = '近现代'
  AND p.creation_year BETWEEN 1900 AND 2000
ORDER BY p.created_at DESC, p.poem_id DESC
LIMIT 10;

-- 6. 核对用户-诗歌评分和收藏的业务唯一约束。
SELECT user_id, poem_id, COUNT(*) AS duplicate_count
FROM poem_rating
GROUP BY user_id, poem_id
HAVING COUNT(*) > 1;

SELECT user_id, poem_id, COUNT(*) AS duplicate_count
FROM poem_favorite
GROUP BY user_id, poem_id
HAVING COUNT(*) > 1;
