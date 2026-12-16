package com.pnfashion.backend.controller;

import com.pnfashion.backend.dto.CategoryDto;
import com.pnfashion.backend.service.CatalogService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/categories")
public class CategoryController {

    private final CatalogService catalogService;

    public CategoryController(CatalogService catalogService) {
        this.catalogService = catalogService;
    }

    public record CategoryRequest(String nameKh, String iconUrl) {}

    @GetMapping
    public List<CategoryDto> getCategories() {
        return catalogService.getAllCategories();
    }

    @PostMapping
    public ResponseEntity<CategoryDto> createCategory(@RequestBody CategoryRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED)
            .body(catalogService.createCategory(req.nameKh(), req.iconUrl()));
    }

    @PutMapping("/{id}")
    public CategoryDto updateCategory(@PathVariable Long id, @RequestBody CategoryRequest req) {
        return catalogService.updateCategory(id, req.nameKh(), req.iconUrl());
    }

    @DeleteMapping("/{id}")
    public Map<String, String> deleteCategory(@PathVariable Long id) {
        catalogService.deleteCategory(id);
        return Map.of("message", "Category deleted");
    }
}
