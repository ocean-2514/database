package cn.edu.poetry.controller;

import cn.edu.poetry.repository.PoetryRepository;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Collections;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin")
public class AdminController {
    private final PoetryRepository repository;
    public AdminController(PoetryRepository repository) { this.repository = repository; }

    @GetMapping("/poets") public List<Map<String, Object>> poets() { return repository.adminPoets(); }
    @GetMapping("/genres") public List<Map<String, Object>> genres() { return repository.adminGenres(); }
    @GetMapping("/poems") public List<Map<String, Object>> poems() { return repository.adminPoems(); }

    @PostMapping("/poets") public Map<String, Object> addPoet(@RequestBody Map<String, Object> body) { return id("poetId", repository.savePoet(null, body)); }
    @PutMapping("/poets/{id}") public Map<String, Object> editPoet(@PathVariable long id, @RequestBody Map<String, Object> body) { return id("poetId", repository.savePoet(id, body)); }
    @PostMapping("/genres") public Map<String, Object> addGenre(@RequestBody Map<String, Object> body) { return id("genreId", repository.saveGenre(null, body)); }
    @PutMapping("/genres/{id}") public Map<String, Object> editGenre(@PathVariable long id, @RequestBody Map<String, Object> body) { return id("genreId", repository.saveGenre(id, body)); }
    @PostMapping("/poems") public Map<String, Object> addPoem(@RequestBody Map<String, Object> body) { return id("poemId", repository.savePoem(null, body)); }
    @PutMapping("/poems/{id}") public Map<String, Object> editPoem(@PathVariable long id, @RequestBody Map<String, Object> body) { return id("poemId", repository.savePoem(id, body)); }

    @PatchMapping("/poems/{id}/status")
    public Map<String, Object> status(@PathVariable long id, @RequestBody Map<String, Object> body) {
        repository.setPoemStatus(id, String.valueOf(body.get("status")));
        return Collections.<String, Object>singletonMap("success", true);
    }

    private Map<String, Object> id(String key, long value) { return Collections.<String, Object>singletonMap(key, value); }
}
