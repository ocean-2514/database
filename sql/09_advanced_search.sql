-- 09_advanced_search.sql - 多值包含/排除的高级诗歌检索
USE poetry_db;
SET NAMES utf8mb4;
DROP PROCEDURE IF EXISTS sp_search_poems_advanced;

DELIMITER $$

-- 高级组合检索：保留原 sp_search_poems 签名，避免影响已有调用。
-- 每项 JSON 数组中多个值按 OR 匹配；诗人 ID/姓名作为同一筛选项，也按 OR 匹配。
-- 命中任意排除项即排除；关键词、诗人、流派、年份、诗集之间按 AND 组合。
-- JSON 数组为 NULL 或空数组表示不使用该筛选；未知创作年份不会被排除年份筛掉。
-- p_year_from/p_year_to 为可选范围；p_years/p_excluded_years 支持多个精确年份。
CREATE PROCEDURE sp_search_poems_advanced (
  IN p_keywords JSON,
  IN p_excluded_keywords JSON,
  IN p_poet_ids JSON,
  IN p_excluded_poet_ids JSON,
  IN p_poet_names JSON,
  IN p_excluded_poet_names JSON,
  IN p_genre_names JSON,
  IN p_excluded_genre_names JSON,
  IN p_year_from SMALLINT,
  IN p_year_to SMALLINT,
  IN p_years JSON,
  IN p_excluded_years JSON,
  IN p_collection_names JSON,
  IN p_excluded_collection_names JSON,
  IN p_order_by TINYINT,
  IN p_page INT,
  IN p_page_size INT
)
BEGIN
  DECLARE v_page INT;
  DECLARE v_page_size INT;
  DECLARE v_offset INT;

  IF (p_keywords IS NOT NULL AND JSON_TYPE(p_keywords) <> 'ARRAY')
     OR (p_excluded_keywords IS NOT NULL AND JSON_TYPE(p_excluded_keywords) <> 'ARRAY')
     OR (p_poet_ids IS NOT NULL AND JSON_TYPE(p_poet_ids) <> 'ARRAY')
     OR (p_excluded_poet_ids IS NOT NULL AND JSON_TYPE(p_excluded_poet_ids) <> 'ARRAY')
     OR (p_poet_names IS NOT NULL AND JSON_TYPE(p_poet_names) <> 'ARRAY')
     OR (p_excluded_poet_names IS NOT NULL AND JSON_TYPE(p_excluded_poet_names) <> 'ARRAY')
     OR (p_genre_names IS NOT NULL AND JSON_TYPE(p_genre_names) <> 'ARRAY')
     OR (p_excluded_genre_names IS NOT NULL AND JSON_TYPE(p_excluded_genre_names) <> 'ARRAY')
     OR (p_years IS NOT NULL AND JSON_TYPE(p_years) <> 'ARRAY')
     OR (p_excluded_years IS NOT NULL AND JSON_TYPE(p_excluded_years) <> 'ARRAY')
     OR (p_collection_names IS NOT NULL AND JSON_TYPE(p_collection_names) <> 'ARRAY')
     OR (p_excluded_collection_names IS NOT NULL AND JSON_TYPE(p_excluded_collection_names) <> 'ARRAY') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = '多值筛选参数必须为 JSON 数组或 NULL';
  END IF;

  SET v_page = GREATEST(COALESCE(p_page, 1), 1);
  SET v_page_size = LEAST(GREATEST(COALESCE(p_page_size, 10), 1), 100);
  SET v_offset = (v_page - 1) * v_page_size;

  SELECT COUNT(DISTINCT p.poem_id) AS total_count
  FROM poem AS p
  JOIN poet AS pt ON pt.poet_id = p.poet_id
  WHERE p.publication_status = 'published'
    AND (p_keywords IS NULL OR JSON_LENGTH(p_keywords) = 0 OR EXISTS (
      SELECT 1
      FROM JSON_TABLE(
        p_keywords,
        '$[*]' COLUMNS (keyword VARCHAR(255) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS included_keywords
      WHERE TRIM(included_keywords.keyword) <> ''
        AND (p.title LIKE CONCAT('%', included_keywords.keyword, '%')
             OR p.content LIKE CONCAT('%', included_keywords.keyword, '%'))
    ))
    AND (p_excluded_keywords IS NULL OR JSON_LENGTH(p_excluded_keywords) = 0 OR NOT EXISTS (
      SELECT 1
      FROM JSON_TABLE(
        p_excluded_keywords,
        '$[*]' COLUMNS (keyword VARCHAR(255) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS excluded_keywords
      WHERE TRIM(excluded_keywords.keyword) <> ''
        AND (p.title LIKE CONCAT('%', excluded_keywords.keyword, '%')
             OR p.content LIKE CONCAT('%', excluded_keywords.keyword, '%'))
    ))
    AND (
      ((p_poet_ids IS NULL OR JSON_LENGTH(p_poet_ids) = 0)
       AND (p_poet_names IS NULL OR JSON_LENGTH(p_poet_names) = 0))
      OR (p_poet_ids IS NOT NULL AND JSON_LENGTH(p_poet_ids) > 0 AND EXISTS (
        SELECT 1
        FROM JSON_TABLE(
          p_poet_ids,
          '$[*]' COLUMNS (poet_id BIGINT UNSIGNED PATH '$' ERROR ON EMPTY ERROR ON ERROR)
        ) AS included_poet_ids
        WHERE included_poet_ids.poet_id = p.poet_id
      ))
      OR (p_poet_names IS NOT NULL AND JSON_LENGTH(p_poet_names) > 0 AND EXISTS (
        SELECT 1
        FROM JSON_TABLE(
          p_poet_names,
          '$[*]' COLUMNS (poet_name VARCHAR(100) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
        ) AS included_poet_names
        WHERE TRIM(included_poet_names.poet_name) <> ''
          AND pt.name LIKE CONCAT('%', included_poet_names.poet_name, '%')
      ))
    )
    AND (p_excluded_poet_ids IS NULL OR JSON_LENGTH(p_excluded_poet_ids) = 0 OR NOT EXISTS (
      SELECT 1
      FROM JSON_TABLE(
        p_excluded_poet_ids,
        '$[*]' COLUMNS (poet_id BIGINT UNSIGNED PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS excluded_poet_ids
      WHERE excluded_poet_ids.poet_id = p.poet_id
    ))
    AND (p_excluded_poet_names IS NULL OR JSON_LENGTH(p_excluded_poet_names) = 0 OR NOT EXISTS (
      SELECT 1
      FROM JSON_TABLE(
        p_excluded_poet_names,
        '$[*]' COLUMNS (poet_name VARCHAR(100) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS excluded_poet_names
      WHERE TRIM(excluded_poet_names.poet_name) <> ''
        AND pt.name LIKE CONCAT('%', excluded_poet_names.poet_name, '%')
    ))
    AND (p_year_from IS NULL OR p.creation_year >= p_year_from)
    AND (p_year_to IS NULL OR p.creation_year <= p_year_to)
    AND (p_years IS NULL OR JSON_LENGTH(p_years) = 0 OR EXISTS (
      SELECT 1
      FROM JSON_TABLE(
        p_years,
        '$[*]' COLUMNS (creation_year SMALLINT PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS included_years
      WHERE included_years.creation_year = p.creation_year
    ))
    AND (p_excluded_years IS NULL OR JSON_LENGTH(p_excluded_years) = 0
         OR p.creation_year IS NULL OR NOT EXISTS (
      SELECT 1
      FROM JSON_TABLE(
        p_excluded_years,
        '$[*]' COLUMNS (creation_year SMALLINT PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS excluded_years
      WHERE excluded_years.creation_year = p.creation_year
    ))
    AND (p_genre_names IS NULL OR JSON_LENGTH(p_genre_names) = 0 OR EXISTS (
      SELECT 1
      FROM poem_genre AS pg
      JOIN genre AS g ON g.genre_id = pg.genre_id
      CROSS JOIN JSON_TABLE(
        p_genre_names,
        '$[*]' COLUMNS (genre_name VARCHAR(100) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS included_genre_names
      WHERE pg.poem_id = p.poem_id
        AND TRIM(included_genre_names.genre_name) <> ''
        AND g.genre_name LIKE CONCAT('%', included_genre_names.genre_name, '%')
    ))
    AND (p_excluded_genre_names IS NULL OR JSON_LENGTH(p_excluded_genre_names) = 0 OR NOT EXISTS (
      SELECT 1
      FROM poem_genre AS pg
      JOIN genre AS g ON g.genre_id = pg.genre_id
      CROSS JOIN JSON_TABLE(
        p_excluded_genre_names,
        '$[*]' COLUMNS (genre_name VARCHAR(100) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS excluded_genre_names
      WHERE pg.poem_id = p.poem_id
        AND TRIM(excluded_genre_names.genre_name) <> ''
        AND g.genre_name LIKE CONCAT('%', excluded_genre_names.genre_name, '%')
    ))
    AND (p_collection_names IS NULL OR JSON_LENGTH(p_collection_names) = 0 OR EXISTS (
      SELECT 1
      FROM collection_poem AS cp
      JOIN poetry_collection AS pc ON pc.collection_id = cp.collection_id
      CROSS JOIN JSON_TABLE(
        p_collection_names,
        '$[*]' COLUMNS (collection_name VARCHAR(200) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS included_collection_names
      WHERE cp.poem_id = p.poem_id
        AND TRIM(included_collection_names.collection_name) <> ''
        AND pc.collection_name LIKE CONCAT('%', included_collection_names.collection_name, '%')
    ))
    AND (p_excluded_collection_names IS NULL OR JSON_LENGTH(p_excluded_collection_names) = 0 OR NOT EXISTS (
      SELECT 1
      FROM collection_poem AS cp
      JOIN poetry_collection AS pc ON pc.collection_id = cp.collection_id
      CROSS JOIN JSON_TABLE(
        p_excluded_collection_names,
        '$[*]' COLUMNS (collection_name VARCHAR(200) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS excluded_collection_names
      WHERE cp.poem_id = p.poem_id
        AND TRIM(excluded_collection_names.collection_name) <> ''
        AND pc.collection_name LIKE CONCAT('%', excluded_collection_names.collection_name, '%')
    ));

  SELECT p.poem_id,
         p.title,
         pt.name AS poet_name,
         p.creation_year,
         p.poem_form,
         CHAR_LENGTH(p.content) AS word_count,
         COALESCE(r.avg_score, 0) AS avg_score,
         COALESCE(r.rating_count, 0) AS rating_count
  FROM poem AS p
  JOIN poet AS pt ON pt.poet_id = p.poet_id
  LEFT JOIN (
    SELECT poem_id, AVG(score) AS avg_score, COUNT(*) AS rating_count
    FROM poem_rating
    GROUP BY poem_id
  ) AS r ON r.poem_id = p.poem_id
  WHERE p.publication_status = 'published'
    AND (p_keywords IS NULL OR JSON_LENGTH(p_keywords) = 0 OR EXISTS (
      SELECT 1
      FROM JSON_TABLE(
        p_keywords,
        '$[*]' COLUMNS (keyword VARCHAR(255) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS included_keywords
      WHERE TRIM(included_keywords.keyword) <> ''
        AND (p.title LIKE CONCAT('%', included_keywords.keyword, '%')
             OR p.content LIKE CONCAT('%', included_keywords.keyword, '%'))
    ))
    AND (p_excluded_keywords IS NULL OR JSON_LENGTH(p_excluded_keywords) = 0 OR NOT EXISTS (
      SELECT 1
      FROM JSON_TABLE(
        p_excluded_keywords,
        '$[*]' COLUMNS (keyword VARCHAR(255) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS excluded_keywords
      WHERE TRIM(excluded_keywords.keyword) <> ''
        AND (p.title LIKE CONCAT('%', excluded_keywords.keyword, '%')
             OR p.content LIKE CONCAT('%', excluded_keywords.keyword, '%'))
    ))
    AND (
      ((p_poet_ids IS NULL OR JSON_LENGTH(p_poet_ids) = 0)
       AND (p_poet_names IS NULL OR JSON_LENGTH(p_poet_names) = 0))
      OR (p_poet_ids IS NOT NULL AND JSON_LENGTH(p_poet_ids) > 0 AND EXISTS (
        SELECT 1
        FROM JSON_TABLE(
          p_poet_ids,
          '$[*]' COLUMNS (poet_id BIGINT UNSIGNED PATH '$' ERROR ON EMPTY ERROR ON ERROR)
        ) AS included_poet_ids
        WHERE included_poet_ids.poet_id = p.poet_id
      ))
      OR (p_poet_names IS NOT NULL AND JSON_LENGTH(p_poet_names) > 0 AND EXISTS (
        SELECT 1
        FROM JSON_TABLE(
          p_poet_names,
          '$[*]' COLUMNS (poet_name VARCHAR(100) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
        ) AS included_poet_names
        WHERE TRIM(included_poet_names.poet_name) <> ''
          AND pt.name LIKE CONCAT('%', included_poet_names.poet_name, '%')
      ))
    )
    AND (p_excluded_poet_ids IS NULL OR JSON_LENGTH(p_excluded_poet_ids) = 0 OR NOT EXISTS (
      SELECT 1
      FROM JSON_TABLE(
        p_excluded_poet_ids,
        '$[*]' COLUMNS (poet_id BIGINT UNSIGNED PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS excluded_poet_ids
      WHERE excluded_poet_ids.poet_id = p.poet_id
    ))
    AND (p_excluded_poet_names IS NULL OR JSON_LENGTH(p_excluded_poet_names) = 0 OR NOT EXISTS (
      SELECT 1
      FROM JSON_TABLE(
        p_excluded_poet_names,
        '$[*]' COLUMNS (poet_name VARCHAR(100) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS excluded_poet_names
      WHERE TRIM(excluded_poet_names.poet_name) <> ''
        AND pt.name LIKE CONCAT('%', excluded_poet_names.poet_name, '%')
    ))
    AND (p_year_from IS NULL OR p.creation_year >= p_year_from)
    AND (p_year_to IS NULL OR p.creation_year <= p_year_to)
    AND (p_years IS NULL OR JSON_LENGTH(p_years) = 0 OR EXISTS (
      SELECT 1
      FROM JSON_TABLE(
        p_years,
        '$[*]' COLUMNS (creation_year SMALLINT PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS included_years
      WHERE included_years.creation_year = p.creation_year
    ))
    AND (p_excluded_years IS NULL OR JSON_LENGTH(p_excluded_years) = 0
         OR p.creation_year IS NULL OR NOT EXISTS (
      SELECT 1
      FROM JSON_TABLE(
        p_excluded_years,
        '$[*]' COLUMNS (creation_year SMALLINT PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS excluded_years
      WHERE excluded_years.creation_year = p.creation_year
    ))
    AND (p_genre_names IS NULL OR JSON_LENGTH(p_genre_names) = 0 OR EXISTS (
      SELECT 1
      FROM poem_genre AS pg
      JOIN genre AS g ON g.genre_id = pg.genre_id
      CROSS JOIN JSON_TABLE(
        p_genre_names,
        '$[*]' COLUMNS (genre_name VARCHAR(100) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS included_genre_names
      WHERE pg.poem_id = p.poem_id
        AND TRIM(included_genre_names.genre_name) <> ''
        AND g.genre_name LIKE CONCAT('%', included_genre_names.genre_name, '%')
    ))
    AND (p_excluded_genre_names IS NULL OR JSON_LENGTH(p_excluded_genre_names) = 0 OR NOT EXISTS (
      SELECT 1
      FROM poem_genre AS pg
      JOIN genre AS g ON g.genre_id = pg.genre_id
      CROSS JOIN JSON_TABLE(
        p_excluded_genre_names,
        '$[*]' COLUMNS (genre_name VARCHAR(100) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS excluded_genre_names
      WHERE pg.poem_id = p.poem_id
        AND TRIM(excluded_genre_names.genre_name) <> ''
        AND g.genre_name LIKE CONCAT('%', excluded_genre_names.genre_name, '%')
    ))
    AND (p_collection_names IS NULL OR JSON_LENGTH(p_collection_names) = 0 OR EXISTS (
      SELECT 1
      FROM collection_poem AS cp
      JOIN poetry_collection AS pc ON pc.collection_id = cp.collection_id
      CROSS JOIN JSON_TABLE(
        p_collection_names,
        '$[*]' COLUMNS (collection_name VARCHAR(200) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS included_collection_names
      WHERE cp.poem_id = p.poem_id
        AND TRIM(included_collection_names.collection_name) <> ''
        AND pc.collection_name LIKE CONCAT('%', included_collection_names.collection_name, '%')
    ))
    AND (p_excluded_collection_names IS NULL OR JSON_LENGTH(p_excluded_collection_names) = 0 OR NOT EXISTS (
      SELECT 1
      FROM collection_poem AS cp
      JOIN poetry_collection AS pc ON pc.collection_id = cp.collection_id
      CROSS JOIN JSON_TABLE(
        p_excluded_collection_names,
        '$[*]' COLUMNS (collection_name VARCHAR(200) PATH '$' ERROR ON EMPTY ERROR ON ERROR)
      ) AS excluded_collection_names
      WHERE cp.poem_id = p.poem_id
        AND TRIM(excluded_collection_names.collection_name) <> ''
        AND pc.collection_name LIKE CONCAT('%', excluded_collection_names.collection_name, '%')
    ))
  ORDER BY
    CASE WHEN p_order_by = 1 THEN r.avg_score END DESC,
    CASE WHEN p_order_by = 2 THEN p.title END ASC,
    p.created_at DESC,
    p.poem_id DESC
  LIMIT v_page_size OFFSET v_offset;
END$$

DELIMITER ;
