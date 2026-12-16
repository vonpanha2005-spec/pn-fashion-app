package com.pnfashion.backend.controller;

import com.pnfashion.backend.entity.Promotion;
import com.pnfashion.backend.exception.BadRequestException;
import com.pnfashion.backend.exception.ResourceNotFoundException;
import com.pnfashion.backend.repository.PromotionRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Comparator;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/promotions")
public class PromotionController {

    private final PromotionRepository promotionRepository;

    public PromotionController(PromotionRepository promotionRepository) {
        this.promotionRepository = promotionRepository;
    }

    public record PromotionRequest(
        String title,
        String subtitle,
        String code,
        Integer discountPercent,
        String bannerImageUrl,
        Boolean active
    ) {}

    @GetMapping
    public List<Promotion> getAll() {
        return promotionRepository.findAll().stream()
            .sorted(Comparator.comparing(Promotion::getId))
            .toList();
    }

    @PostMapping
    public ResponseEntity<Promotion> create(@RequestBody PromotionRequest req) {
        if (req.title() == null || req.title().isBlank() || req.code() == null || req.code().isBlank()) {
            throw new BadRequestException("Promotion title and code are required");
        }
        String cleanCode = req.code().trim().toUpperCase();
        if (promotionRepository.findByCodeIgnoreCase(cleanCode).isPresent()) {
            throw new BadRequestException("Promotion code already exists: " + cleanCode);
        }
        Promotion promo = new Promotion(
            req.title().trim(),
            req.subtitle() != null ? req.subtitle().trim() : "",
            cleanCode,
            req.discountPercent() != null ? req.discountPercent() : 10,
            req.bannerImageUrl() != null && !req.bannerImageUrl().isBlank()
                ? req.bannerImageUrl().trim()
                : "assets/images/hero_banner.png",
            req.active() != null ? req.active() : true
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(promotionRepository.save(promo));
    }

    @PutMapping("/{id}")
    public Promotion update(@PathVariable Long id, @RequestBody PromotionRequest req) {
        Promotion promo = promotionRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Promotion not found: " + id));
        if (req.title() != null && !req.title().isBlank()) promo.setTitle(req.title().trim());
        if (req.subtitle() != null) promo.setSubtitle(req.subtitle().trim());
        if (req.code() != null && !req.code().isBlank()) promo.setCode(req.code().trim().toUpperCase());
        if (req.discountPercent() != null) promo.setDiscountPercent(req.discountPercent());
        if (req.bannerImageUrl() != null && !req.bannerImageUrl().isBlank()) {
            promo.setBannerImageUrl(req.bannerImageUrl().trim());
        }
        if (req.active() != null) promo.setActive(req.active());
        return promotionRepository.save(promo);
    }

    @DeleteMapping("/{id}")
    public Map<String, String> delete(@PathVariable Long id) {
        Promotion promo = promotionRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Promotion not found: " + id));
        promotionRepository.delete(promo);
        return Map.of("message", "Promotion deleted");
    }
}
