"""诗歌检索、详情、全文检索与管理端写操作。"""
import json
from decimal import Decimal, ROUND_HALF_UP

from ..db import call_procedure, execute, fetch_all, fetch_one, fetch_scalar, procedure_results


def search_poems(filters: dict, year_from, year_to, order_by, page, page_size):
    def values(key):
        return json.dumps(filters[key], ensure_ascii=False) if filters[key] else None

    # 参数顺序与 sql/09_advanced_search.sql 一致。第一组是总数，第二组是当前页。
    params = [
        values("keyword"), values("excludedKeyword"),
        values("poetId"), values("excludedPoetId"),
        values("poetName"), values("excludedPoetName"),
        values("genre"), values("excludedGenre"),
        year_from, year_to, values("year"), values("excludedYear"),
        values("collectionName"), values("excludedCollectionName"),
        order_by, page, page_size,
    ]
    placeholders = ", ".join(["%s"] * len(params))
    counts, rows = procedure_results(f"CALL sp_search_poems_advanced({placeholders})", params)
    total = counts[0]["total_count"]
    if not rows:
        return total, []

    # 09 不返回评论和收藏数，仅对当前页批量补齐，保持原接口字段。
    ids = [row["poem_id"] for row in rows]
    placeholders = ", ".join(["%s"] * len(ids))
    metrics = fetch_all(
        f"""
        SELECT p.poem_id,
               (SELECT COUNT(*) FROM poem_comment c WHERE c.poem_id = p.poem_id) AS commentCount,
               (SELECT COUNT(*) FROM poem_favorite f WHERE f.poem_id = p.poem_id) AS favoriteCount
        FROM poem p WHERE p.poem_id IN ({placeholders})
        """,
        ids,
    )
    by_id = {item["poem_id"]: item for item in metrics}
    return total, [
        {
            "poemId": row["poem_id"],
            "title": row["title"],
            "poetName": row["poet_name"],
            "createYear": row["creation_year"],
            "form": row["poem_form"],
            "wordCount": row["word_count"],
            "avgScore": float(Decimal(str(row["avg_score"])).quantize(Decimal("0.1"), ROUND_HALF_UP)),
            "ratingCount": row["rating_count"],
            "commentCount": by_id[row["poem_id"]]["commentCount"],
            "favoriteCount": by_id[row["poem_id"]]["favoriteCount"],
        }
        for row in rows
    ]


def get_poem_detail(poem_id: int) -> dict | None:
    return fetch_one(
        """
        SELECT poem_id AS poemId,
               title,
               content,
               creation_year AS createYear,
               poem_form AS form,
               word_count AS wordCount,
               appreciation,
               poet_id AS poetId,
               poet_name AS poetName,
               pen_name AS penName,
               birth_year AS birthYear,
               death_year AS deathYear,
               nationality,
               genres,
               collections,
               avg_score AS avgScore,
               rating_count AS ratingCount,
               comment_count AS commentCount,
               favorite_count AS favoriteCount
        FROM v_poem_detail
        WHERE poem_id = %s
        """,
        [poem_id],
    )


def count_published_poem(poem_id: int) -> int:
    return int(
        fetch_scalar(
            "SELECT COUNT(*) AS total FROM poem "
            "WHERE poem_id = %s AND publication_status = 'published'",
            [poem_id],
        )
    )


def count_poem(poem_id: int) -> int:
    return int(
        fetch_scalar("SELECT COUNT(*) AS total FROM poem WHERE poem_id = %s", [poem_id])
    )


def fulltext_search(keyword: str) -> list[dict]:
    rows = call_procedure("CALL sp_fulltext_search_poems(%s)", [keyword])
    return [
        {
            "poemId": row["poem_id"],
            "title": row["title"],
            "createYear": row["create_year"],
            "relevance": row["relevance"],
        }
        for row in rows
    ]


# ---------------- 管理端 ----------------


def insert_poem(title, content, create_year, form, appreciation, poet_id) -> int:
    _, poem_id = execute(
        """
        INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
        VALUES (%s, %s, %s, %s, %s, %s)
        """,
        [title, content, create_year, form, appreciation, poet_id],
    )
    return int(poem_id)


def update_poem(poem_id, title, content, create_year, form, appreciation, poet_id) -> int:
    rowcount, _ = execute(
        """
        UPDATE poem
        SET title = %s,
            content = %s,
            creation_year = %s,
            poem_form = %s,
            appreciation = %s,
            poet_id = %s
        WHERE poem_id = %s
        """,
        [title, content, create_year, form, appreciation, poet_id, poem_id],
    )
    return rowcount


def update_publication_status(poem_id: int, status: str) -> int:
    rowcount, _ = execute(
        "UPDATE poem SET publication_status = %s WHERE poem_id = %s",
        [status, poem_id],
    )
    return rowcount


def delete_poem(poem_id: int) -> int:
    rowcount, _ = execute("DELETE FROM poem WHERE poem_id = %s", [poem_id])
    return rowcount
