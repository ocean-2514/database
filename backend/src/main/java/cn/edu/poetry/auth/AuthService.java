package cn.edu.poetry.auth;

import cn.edu.poetry.common.ApiException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.dao.EmptyResultDataAccessException;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Collections;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class AuthService {
    private final NamedParameterJdbcTemplate jdbc;
    private final BCryptPasswordEncoder encoder;
    private final long sessionHours;
    private final Map<String, Session> sessions = new ConcurrentHashMap<String, Session>();

    public AuthService(NamedParameterJdbcTemplate jdbc,
                       BCryptPasswordEncoder encoder,
                       @Value("${app.session-hours:12}") long sessionHours) {
        this.jdbc = jdbc;
        this.encoder = encoder;
        this.sessionHours = sessionHours;
    }

    public Map<String, Object> register(String username, String email, String password) {
        username = trim(username);
        email = trim(email);
        validate(username, email, password);
        String sql = "INSERT INTO app_user(username,password_hash,email,role,account_status) " +
                "VALUES(:username,:hash,:email,'user','active')";
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("username", username).addValue("hash", encoder.encode(password)).addValue("email", email);
        KeyHolder key = new GeneratedKeyHolder();
        jdbc.update(sql, params, key, new String[]{"user_id"});
        return login(username, password);
    }

    public Map<String, Object> login(String account, String password) {
        account = trim(account);
        if (account.isEmpty() || password == null || password.isEmpty()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "请输入账号和密码");
        }
        String sql = "SELECT user_id,username,password_hash,role,account_status,email " +
                "FROM app_user WHERE username=:account OR email=:account LIMIT 1";
        Map<String, Object> row;
        try {
            row = jdbc.queryForMap(sql, Collections.singletonMap("account", account));
        } catch (EmptyResultDataAccessException ex) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "账号或密码错误");
        }
        if (!"active".equals(row.get("account_status"))) {
            throw new ApiException(HttpStatus.FORBIDDEN, "账号已停用");
        }
        if (!encoder.matches(password, String.valueOf(row.get("password_hash")))) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "账号或密码错误");
        }
        CurrentUser user = new CurrentUser(((Number) row.get("user_id")).longValue(),
                String.valueOf(row.get("username")), String.valueOf(row.get("role")));
        String token = UUID.randomUUID().toString().replace("-", "");
        sessions.put(token, new Session(user, Instant.now().plus(sessionHours, ChronoUnit.HOURS)));
        return userResponse(token, user, String.valueOf(row.get("email")));
    }

    public CurrentUser authenticate(String header) {
        String token = bearer(header);
        Session session = token == null ? null : sessions.get(token);
        if (session == null || session.expiresAt.isBefore(Instant.now())) {
            if (token != null) sessions.remove(token);
            return null;
        }
        return session.user;
    }

    public void logout(String header) {
        String token = bearer(header);
        if (token != null) sessions.remove(token);
    }

    private Map<String, Object> userResponse(String token, CurrentUser user, String email) {
        Map<String, Object> result = new java.util.LinkedHashMap<String, Object>();
        result.put("token", token);
        result.put("userId", user.getUserId());
        result.put("username", user.getUsername());
        result.put("email", email);
        result.put("role", user.getRole());
        return result;
    }

    private void validate(String username, String email, String password) {
        if (username.length() < 2 || username.length() > 50) throw new ApiException(HttpStatus.BAD_REQUEST, "用户名长度应为 2—50 个字符");
        if (!email.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) throw new ApiException(HttpStatus.BAD_REQUEST, "邮箱格式不正确");
        if (password == null || password.length() < 6 || password.length() > 72) throw new ApiException(HttpStatus.BAD_REQUEST, "密码长度应为 6—72 个字符");
    }

    private String trim(String value) { return value == null ? "" : value.trim(); }
    private String bearer(String header) {
        return header != null && header.startsWith("Bearer ") ? header.substring(7).trim() : null;
    }

    private static class Session {
        final CurrentUser user;
        final Instant expiresAt;
        Session(CurrentUser user, Instant expiresAt) { this.user = user; this.expiresAt = expiresAt; }
    }
}
