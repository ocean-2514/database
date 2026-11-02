package cn.edu.poetry.auth;

import cn.edu.poetry.common.ApiException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@Component
public class AuthInterceptor implements HandlerInterceptor {
    public static final String USER_ATTRIBUTE = "currentUser";
    private final AuthService authService;

    public AuthInterceptor(AuthService authService) {
        this.authService = authService;
    }

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        CurrentUser user = authService.authenticate(request.getHeader("Authorization"));
        if (user == null) throw new ApiException(HttpStatus.UNAUTHORIZED, "请先登录");
        if (request.getRequestURI().startsWith("/api/admin/") && !user.isAdmin()) {
            throw new ApiException(HttpStatus.FORBIDDEN, "需要管理员权限");
        }
        request.setAttribute(USER_ATTRIBUTE, user);
        return true;
    }
}
