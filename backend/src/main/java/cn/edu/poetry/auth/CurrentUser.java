package cn.edu.poetry.auth;

public class CurrentUser {
    private final long userId;
    private final String username;
    private final String role;

    public CurrentUser(long userId, String username, String role) {
        this.userId = userId;
        this.username = username;
        this.role = role;
    }

    public long getUserId() { return userId; }
    public String getUsername() { return username; }
    public String getRole() { return role; }
    public boolean isAdmin() { return "admin".equals(role); }
}
