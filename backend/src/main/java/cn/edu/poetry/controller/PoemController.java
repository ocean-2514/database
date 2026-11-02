package cn.edu.poetry.controller;

import cn.edu.poetry.auth.AuthInterceptor;
import cn.edu.poetry.auth.AuthService;
import cn.edu.poetry.auth.CurrentUser;
import cn.edu.poetry.common.ApiException;
import cn.edu.poetry.repository.PoetryRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import javax.servlet.http.HttpServletRequest;
import java.util.Collections;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class PoemController {
    private final PoetryRepository repository;
    private final AuthService authService;

    public PoemController(PoetryRepository repository, AuthService authService) {
        this.repository = repository; this.authService = authService;
    }

    @GetMapping("/poems")
    public Map<String, Object> search(@RequestParam Map<String, String> filters) { return repository.search(filters); }

    @GetMapping("/poems/{id}")
    public Map<String, Object> detail(@PathVariable long id,
                                      @RequestHeader(value = "Authorization", required = false) String header) {
        return repository.detail(id, authService.authenticate(header));
    }

    @GetMapping("/catalog/options")
    public Map<String, Object> options() { return repository.options(); }

    @PutMapping("/poems/{id}/rating")
    public Map<String, Object> rate(@PathVariable long id, @RequestBody Map<String, Object> body, HttpServletRequest request) {
        int score;
        try { score = Integer.parseInt(String.valueOf(body.get("score"))); }
        catch (NumberFormatException ex) { throw new ApiException(HttpStatus.BAD_REQUEST, "评分必须为 1—5 分"); }
        repository.rate(user(request).getUserId(), id, score);
        return success();
    }

    @PutMapping("/poems/{id}/favorite")
    public Map<String, Object> favorite(@PathVariable long id, @RequestBody Map<String, Object> body, HttpServletRequest request) {
        repository.favorite(user(request).getUserId(), id, text(body.get("favoriteType")));
        return success();
    }

    @DeleteMapping("/poems/{id}/favorite")
    public Map<String, Object> unfavorite(@PathVariable long id, HttpServletRequest request) {
        repository.unfavorite(user(request).getUserId(), id); return success();
    }

    @GetMapping("/me/favorites")
    public List<Map<String, Object>> favorites(HttpServletRequest request) { return repository.favorites(user(request).getUserId()); }

    @PostMapping("/poems/{id}/comments")
    public Map<String, Object> comment(@PathVariable long id, @RequestBody Map<String, Object> body, HttpServletRequest request) {
        return Collections.<String, Object>singletonMap("commentId", repository.addComment(user(request).getUserId(), id, text(body.get("content"))));
    }

    @PutMapping("/comments/{id}")
    public Map<String, Object> updateComment(@PathVariable long id, @RequestBody Map<String, Object> body, HttpServletRequest request) {
        repository.updateComment(user(request), id, text(body.get("content"))); return success();
    }

    @DeleteMapping("/comments/{id}")
    public Map<String, Object> deleteComment(@PathVariable long id, HttpServletRequest request) {
        repository.deleteComment(user(request), id); return success();
    }

    private CurrentUser user(HttpServletRequest request) { return (CurrentUser) request.getAttribute(AuthInterceptor.USER_ATTRIBUTE); }
    private String text(Object value) { return value == null ? null : String.valueOf(value); }
    private Map<String, Object> success() { return Collections.<String, Object>singletonMap("success", true); }
}
