package cn.edu.poetry.controller;

import cn.edu.poetry.auth.AuthInterceptor;
import cn.edu.poetry.auth.AuthService;
import cn.edu.poetry.auth.CurrentUser;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import javax.servlet.http.HttpServletRequest;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final AuthService authService;

    public AuthController(AuthService authService) { this.authService = authService; }

    @PostMapping("/register")
    public Map<String, Object> register(@RequestBody Map<String, Object> body) {
        return authService.register(text(body, "username"), text(body, "email"), text(body, "password"));
    }

    @PostMapping("/login")
    public Map<String, Object> login(@RequestBody Map<String, Object> body) {
        return authService.login(text(body, "account"), text(body, "password"));
    }

    @GetMapping("/me")
    public Map<String, Object> me(HttpServletRequest request) {
        CurrentUser user = (CurrentUser) request.getAttribute(AuthInterceptor.USER_ATTRIBUTE);
        Map<String, Object> result = new LinkedHashMap<String, Object>();
        result.put("userId", user.getUserId());
        result.put("username", user.getUsername());
        result.put("role", user.getRole());
        return result;
    }

    @PostMapping("/logout")
    public Map<String, Object> logout(@RequestHeader(value = "Authorization", required = false) String header) {
        authService.logout(header);
        return java.util.Collections.<String, Object>singletonMap("success", true);
    }

    private String text(Map<String, Object> body, String key) {
        Object value = body.get(key);
        return value == null ? null : String.valueOf(value);
    }
}
