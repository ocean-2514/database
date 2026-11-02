package cn.edu.poetry.repository;

import cn.edu.poetry.auth.CurrentUser;
import cn.edu.poetry.common.ApiException;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Repository
public class PoetryRepository {
    private final NamedParameterJdbcTemplate jdbc;

    public PoetryRepository(NamedParameterJdbcTemplate jdbc) { this.jdbc = jdbc; }

    public Map<String, Object> search(Map<String, String> filters) {
        int page = boundedInt(filters.get("page"), 1, 1, 100000);
        int size = boundedInt(filters.get("size"), 12, 1, 50);
        MapSqlParameterSource params = new MapSqlParameterSource();
        StringBuilder where = new StringBuilder(" WHERE p.publication_status='published' ");
        like(where, params, filters, "keyword", " AND (p.title LIKE :keyword OR p.content LIKE :keyword) ");
        like(where, params, filters, "poet", " AND pt.name LIKE :poet ");
        equal(where, params, filters, "dynasty", " AND pt.dynasty=:dynasty ");
        equal(where, params, filters, "form", " AND p.poem_form=:form ");
        integerBound(where, params, filters, "yearFrom", " AND p.creation_year>=:yearFrom ");
        integerBound(where, params, filters, "yearTo", " AND p.creation_year<=:yearTo ");
        if (has(filters, "genre")) {
            where.append(" AND EXISTS (SELECT 1 FROM poem_genre pg JOIN genre g ON g.genre_id=pg.genre_id " +
                    "WHERE pg.poem_id=p.poem_id AND g.genre_name=:genre) ");
            params.addValue("genre", filters.get("genre").trim());
        }
        if (has(filters, "collection")) {
            where.append(" AND EXISTS (SELECT 1 FROM collection_poem cp JOIN poetry_collection pc " +
                    "ON pc.collection_id=cp.collection_id WHERE cp.poem_id=p.poem_id " +
                    "AND pc.collection_name LIKE :collection) ");
            params.addValue("collection", "%" + filters.get("collection").trim() + "%");
        }

        String from = " FROM poem p JOIN poet pt ON pt.poet_id=p.poet_id ";
        Long total = jdbc.queryForObject("SELECT COUNT(*)" + from + where, params, Long.class);
        String order;
        if ("score".equals(filters.get("sort"))) order = " avg_score DESC,p.poem_id DESC ";
        else if ("title".equals(filters.get("sort"))) order = " p.title ASC,p.poem_id DESC ";
        else order = " p.created_at DESC,p.poem_id DESC ";
        params.addValue("limit", size).addValue("offset", (page - 1) * size);
        String sql = "SELECT p.poem_id,p.title,pt.name poet_name,pt.dynasty,p.creation_year,p.poem_form," +
                "CHAR_LENGTH(p.content) word_count,COALESCE(ROUND(AVG(r.score),2),0) avg_score," +
                "COUNT(DISTINCT r.rating_id) rating_count,COUNT(DISTINCT c.comment_id) comment_count," +
                "COUNT(DISTINCT f.favorite_id) favorite_count" + from +
                " LEFT JOIN poem_rating r ON r.poem_id=p.poem_id" +
                " LEFT JOIN poem_comment c ON c.poem_id=p.poem_id" +
                " LEFT JOIN poem_favorite f ON f.poem_id=p.poem_id" + where +
                " GROUP BY p.poem_id,p.title,pt.name,pt.dynasty,p.creation_year,p.poem_form,p.content" +
                " ORDER BY " + order + " LIMIT :limit OFFSET :offset";
        List<Map<String, Object>> items = jdbc.queryForList(sql, params);
        Map<String, Object> result = new LinkedHashMap<String, Object>();
        result.put("items", items); result.put("total", total == null ? 0 : total);
        result.put("page", page); result.put("size", size);
        result.put("pages", total == null ? 0 : (total + size - 1) / size);
        return result;
    }

    public Map<String, Object> detail(long poemId, CurrentUser user) {
        String sql = "SELECT * FROM v_poem_detail WHERE poem_id=:id";
        Map<String, Object> detail;
        try { detail = new LinkedHashMap<String, Object>(jdbc.queryForMap(sql, id(poemId))); }
        catch (Exception ex) { throw new ApiException(HttpStatus.NOT_FOUND, "诗歌不存在或已下架"); }
        String comments = "SELECT c.comment_id,c.content,c.like_count,c.created_at,c.updated_at," +
                "u.user_id,u.username FROM poem_comment c JOIN app_user u ON u.user_id=c.user_id " +
                "WHERE c.poem_id=:id ORDER BY c.created_at DESC,c.comment_id DESC LIMIT 100";
        detail.put("comments", jdbc.queryForList(comments, id(poemId)));
        if (user != null) {
            MapSqlParameterSource p = userPoem(user.getUserId(), poemId);
            List<Map<String, Object>> rating = jdbc.queryForList(
                    "SELECT score FROM poem_rating WHERE user_id=:userId AND poem_id=:poemId", p);
            List<Map<String, Object>> favorite = jdbc.queryForList(
                    "SELECT favorite_type FROM poem_favorite WHERE user_id=:userId AND poem_id=:poemId", p);
            detail.put("myRating", rating.isEmpty() ? null : rating.get(0).get("score"));
            detail.put("favorite", !favorite.isEmpty());
            detail.put("favoriteType", favorite.isEmpty() ? null : favorite.get(0).get("favorite_type"));
        }
        return detail;
    }

    public Map<String, Object> options() {
        Map<String, Object> result = new LinkedHashMap<String, Object>();
        result.put("dynasties", jdbc.queryForList("SELECT DISTINCT dynasty FROM poet WHERE dynasty IS NOT NULL ORDER BY dynasty", Collections.emptyMap(), String.class));
        result.put("forms", jdbc.queryForList("SELECT DISTINCT poem_form FROM poem WHERE poem_form IS NOT NULL ORDER BY poem_form", Collections.emptyMap(), String.class));
        result.put("genres", jdbc.queryForList("SELECT genre_id,genre_name FROM genre ORDER BY genre_name", Collections.emptyMap()));
        result.put("collections", jdbc.queryForList("SELECT collection_id,collection_name FROM poetry_collection ORDER BY collection_name", Collections.emptyMap()));
        return result;
    }

    public void rate(long userId, long poemId, int score) {
        if (score < 1 || score > 5) throw new ApiException(HttpStatus.BAD_REQUEST, "评分必须为 1—5 分");
        MapSqlParameterSource p = userPoem(userId, poemId).addValue("score", score);
        jdbc.update("INSERT INTO poem_rating(user_id,poem_id,score) VALUES(:userId,:poemId,:score) " +
                "ON DUPLICATE KEY UPDATE score=VALUES(score),updated_at=CURRENT_TIMESTAMP", p);
    }

    public void favorite(long userId, long poemId, String type) {
        type = trim(type);
        if (type.isEmpty()) type = "默认";
        if (type.length() > 50) throw new ApiException(HttpStatus.BAD_REQUEST, "收藏分类不能超过 50 个字符");
        MapSqlParameterSource p = userPoem(userId, poemId).addValue("type", type);
        jdbc.update("INSERT INTO poem_favorite(user_id,poem_id,favorite_type) VALUES(:userId,:poemId,:type) " +
                "ON DUPLICATE KEY UPDATE favorite_type=VALUES(favorite_type),favorited_at=CURRENT_TIMESTAMP", p);
    }

    public void unfavorite(long userId, long poemId) {
        jdbc.update("DELETE FROM poem_favorite WHERE user_id=:userId AND poem_id=:poemId", userPoem(userId, poemId));
    }

    public List<Map<String, Object>> favorites(long userId) {
        return jdbc.queryForList("SELECT v.*,f.favorite_type,f.favorited_at FROM poem_favorite f " +
                "JOIN v_poem_brief v ON v.poem_id=f.poem_id WHERE f.user_id=:userId ORDER BY f.favorited_at DESC",
                Collections.<String, Object>singletonMap("userId", userId));
    }

    public long addComment(long userId, long poemId, String content) {
        content = trim(content);
        if (content.isEmpty() || content.length() > 2000) throw new ApiException(HttpStatus.BAD_REQUEST, "评论长度应为 1—2000 个字符");
        MapSqlParameterSource p = userPoem(userId, poemId).addValue("content", content);
        KeyHolder key = new GeneratedKeyHolder();
        jdbc.update("INSERT INTO poem_comment(user_id,poem_id,content) VALUES(:userId,:poemId,:content)", p, key, new String[]{"comment_id"});
        return key.getKey().longValue();
    }

    public void updateComment(CurrentUser user, long commentId, String content) {
        content = trim(content);
        if (content.isEmpty() || content.length() > 2000) throw new ApiException(HttpStatus.BAD_REQUEST, "评论长度应为 1—2000 个字符");
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("id", commentId).addValue("content", content).addValue("userId", user.getUserId());
        String guard = user.isAdmin() ? "" : " AND user_id=:userId";
        if (jdbc.update("UPDATE poem_comment SET content=:content WHERE comment_id=:id" + guard, p) == 0) {
            throw new ApiException(HttpStatus.NOT_FOUND, "评论不存在或无权修改");
        }
    }

    public void deleteComment(CurrentUser user, long commentId) {
        MapSqlParameterSource p = new MapSqlParameterSource().addValue("id", commentId).addValue("userId", user.getUserId());
        String guard = user.isAdmin() ? "" : " AND user_id=:userId";
        if (jdbc.update("DELETE FROM poem_comment WHERE comment_id=:id" + guard, p) == 0) {
            throw new ApiException(HttpStatus.NOT_FOUND, "评论不存在或无权删除");
        }
    }

    public List<Map<String, Object>> adminPoets() { return jdbc.queryForList("SELECT * FROM poet ORDER BY poet_id DESC", Collections.emptyMap()); }
    public List<Map<String, Object>> adminGenres() { return jdbc.queryForList("SELECT * FROM genre ORDER BY genre_id DESC", Collections.emptyMap()); }
    public List<Map<String, Object>> adminPoems() {
        return jdbc.queryForList("SELECT p.poem_id,p.title,p.creation_year,p.poem_form,p.publication_status,p.poet_id,pt.name poet_name " +
                "FROM poem p JOIN poet pt ON pt.poet_id=p.poet_id ORDER BY p.poem_id DESC", Collections.emptyMap());
    }

    public long savePoet(Long id, Map<String, Object> b) {
        MapSqlParameterSource p = fields(b, "name", "penName", "gender", "birthYear", "deathYear", "nationality", "dynasty", "biography");
        p.addValue("id", id); require(p.getValue("name"), "诗人姓名不能为空");
        if (id == null) return insert("INSERT INTO poet(name,pen_name,gender,birth_year,death_year,nationality,dynasty,biography) " +
                "VALUES(:name,:penName,:gender,:birthYear,:deathYear,:nationality,:dynasty,:biography)", p, "poet_id");
        ensure(jdbc.update("UPDATE poet SET name=:name,pen_name=:penName,gender=:gender,birth_year=:birthYear," +
                "death_year=:deathYear,nationality=:nationality,dynasty=:dynasty,biography=:biography WHERE poet_id=:id", p));
        return id;
    }

    public long saveGenre(Long id, Map<String, Object> b) {
        MapSqlParameterSource p = fields(b, "genreName", "description").addValue("id", id);
        require(p.getValue("genreName"), "流派名称不能为空");
        if (id == null) return insert("INSERT INTO genre(genre_name,description) VALUES(:genreName,:description)", p, "genre_id");
        ensure(jdbc.update("UPDATE genre SET genre_name=:genreName,description=:description WHERE genre_id=:id", p));
        return id;
    }

    @Transactional
    public long savePoem(Long id, Map<String, Object> b) {
        MapSqlParameterSource p = fields(b, "title", "content", "creationYear", "poemForm", "appreciation", "poetId").addValue("id", id);
        require(p.getValue("title"), "标题不能为空"); require(p.getValue("content"), "正文不能为空"); require(p.getValue("poetId"), "请选择诗人");
        long poemId;
        if (id == null) poemId = insert("INSERT INTO poem(title,content,creation_year,poem_form,appreciation,poet_id) " +
                "VALUES(:title,:content,:creationYear,:poemForm,:appreciation,:poetId)", p, "poem_id");
        else {
            ensure(jdbc.update("UPDATE poem SET title=:title,content=:content,creation_year=:creationYear," +
                    "poem_form=:poemForm,appreciation=:appreciation,poet_id=:poetId WHERE poem_id=:id", p));
            poemId = id;
        }
        jdbc.update("DELETE FROM poem_genre WHERE poem_id=:id", id(poemId));
        for (Long genreId : longList(b.get("genreIds"))) {
            jdbc.update("INSERT INTO poem_genre(poem_id,genre_id) VALUES(:poemId,:genreId)",
                    new MapSqlParameterSource().addValue("poemId", poemId).addValue("genreId", genreId));
        }
        return poemId;
    }

    public void setPoemStatus(long id, String status) {
        if (!Arrays.asList("published", "withdrawn").contains(status)) throw new ApiException(HttpStatus.BAD_REQUEST, "状态值无效");
        ensure(jdbc.update("UPDATE poem SET publication_status=:status WHERE poem_id=:id",
                new MapSqlParameterSource().addValue("status", status).addValue("id", id)));
    }

    private MapSqlParameterSource fields(Map<String, Object> body, String... names) {
        MapSqlParameterSource p = new MapSqlParameterSource();
        for (String name : names) p.addValue(name, blankToNull(body.get(name)));
        return p;
    }
    private Object blankToNull(Object value) { return value instanceof String && ((String) value).trim().isEmpty() ? null : value; }
    private void require(Object value, String message) { if (value == null || trim(String.valueOf(value)).isEmpty()) throw new ApiException(HttpStatus.BAD_REQUEST, message); }
    private void ensure(int rows) { if (rows == 0) throw new ApiException(HttpStatus.NOT_FOUND, "记录不存在"); }
    private long insert(String sql, MapSqlParameterSource p, String keyName) {
        KeyHolder key = new GeneratedKeyHolder(); jdbc.update(sql, p, key, new String[]{keyName}); return key.getKey().longValue();
    }
    private List<Long> longList(Object value) {
        List<Long> result = new ArrayList<Long>();
        if (value instanceof Iterable) for (Object item : (Iterable<?>) value) result.add(Long.valueOf(String.valueOf(item)));
        return result;
    }
    private MapSqlParameterSource id(long id) { return new MapSqlParameterSource("id", id); }
    private MapSqlParameterSource userPoem(long userId, long poemId) { return new MapSqlParameterSource().addValue("userId", userId).addValue("poemId", poemId); }
    private String trim(String s) { return s == null ? "" : s.trim(); }
    private boolean has(Map<String, String> f, String key) { return f.get(key) != null && !f.get(key).trim().isEmpty(); }
    private void like(StringBuilder w, MapSqlParameterSource p, Map<String, String> f, String key, String clause) { if (has(f, key)) { w.append(clause); p.addValue(key, "%" + f.get(key).trim() + "%"); } }
    private void equal(StringBuilder w, MapSqlParameterSource p, Map<String, String> f, String key, String clause) { if (has(f, key)) { w.append(clause); p.addValue(key, f.get(key).trim()); } }
    private void integerBound(StringBuilder w, MapSqlParameterSource p, Map<String, String> f, String key, String clause) {
        if (has(f, key)) try { w.append(clause); p.addValue(key, Integer.valueOf(f.get(key))); } catch (NumberFormatException ex) { throw new ApiException(HttpStatus.BAD_REQUEST, "年份格式不正确"); }
    }
    private int boundedInt(String raw, int fallback, int min, int max) {
        try { return Math.max(min, Math.min(max, raw == null ? fallback : Integer.parseInt(raw))); }
        catch (NumberFormatException ex) { return fallback; }
    }
}
