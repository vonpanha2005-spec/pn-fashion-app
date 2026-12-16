package com.pnfashion.backend.controller;

import com.pnfashion.backend.dto.ProductDto;
import com.pnfashion.backend.service.CatalogService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/products")
public class ProductController {

    private final CatalogService catalogService;

    public ProductController(CatalogService catalogService) {
        this.catalogService = catalogService;
    }

    public record ProductUpsertRequest(
        Long categoryId,
        String name,
        String description,
        BigDecimal price,
        BigDecimal originalPrice,
        Integer discountPercent,
        String imageUrl,
        String sizes,
        String colors,
        Boolean isPopular
    ) {}

    @GetMapping
    public List<ProductDto> getProducts(
        @RequestParam(name = "q", required = false) String q,
        @RequestParam(name = "categoryId", required = false) Long categoryId,
        @RequestParam(name = "sortBy", required = false) String sortBy
    ) {
        return catalogService.getProducts(q, categoryId, sortBy);
    }

    @GetMapping("/{id}")
    public ProductDto getProductById(@PathVariable Long id) {
        return catalogService.getProductById(id);
    }

    @PostMapping
    public ResponseEntity<ProductDto> createProduct(@RequestBody ProductUpsertRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(catalogService.createProduct(
            req.categoryId(), req.name(), req.description(), req.price(), req.originalPrice(),
            req.discountPercent(), req.imageUrl(), req.sizes(), req.colors(), req.isPopular()
        ));
    }

    @PutMapping("/{id}")
    public ProductDto updateProduct(@PathVariable Long id, @RequestBody ProductUpsertRequest req) {
        return catalogService.updateProduct(
            id, req.categoryId(), req.name(), req.description(), req.price(), req.originalPrice(),
            req.discountPercent(), req.imageUrl(), req.sizes(), req.colors(), req.isPopular()
        );
    }

    @DeleteMapping("/{id}")
    public Map<String, String> deleteProduct(@PathVariable Long id) {
        catalogService.deleteProduct(id);
        return Map.of("message", "Product deleted");
    }
}
