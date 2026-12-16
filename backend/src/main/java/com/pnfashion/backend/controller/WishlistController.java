package com.pnfashion.backend.controller;

import com.pnfashion.backend.dto.ProductDto;
import com.pnfashion.backend.dto.WishlistToggleRequest;
import com.pnfashion.backend.dto.WishlistToggleResponse;
import com.pnfashion.backend.service.WishlistService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/wishlist")
public class WishlistController {

    private final WishlistService wishlistService;

    public WishlistController(WishlistService wishlistService) {
        this.wishlistService = wishlistService;
    }

    @GetMapping
    public List<ProductDto> getWishlist(@RequestParam(name = "userId", defaultValue = "1") Long userId) {
        return wishlistService.getWishlistByUser(userId);
    }

    @GetMapping("/{userId}")
    public List<ProductDto> getWishlistByUserPath(@PathVariable Long userId) {
        return wishlistService.getWishlistByUser(userId);
    }

    @PostMapping
    public WishlistToggleResponse toggleWishlist(@Valid @RequestBody WishlistToggleRequest request) {
        return wishlistService.toggleWishlist(request.userId(), request.productId());
    }

    @DeleteMapping
    public ResponseEntity<Void> removeWishlist(
        @RequestParam(name = "userId") Long userId,
        @RequestParam(name = "productId") Long productId
    ) {
        wishlistService.removeFromWishlist(userId, productId);
        return ResponseEntity.noContent().build();
    }
}
