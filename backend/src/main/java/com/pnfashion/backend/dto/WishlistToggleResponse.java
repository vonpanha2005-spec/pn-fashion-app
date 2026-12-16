package com.pnfashion.backend.dto;

public record WishlistToggleResponse(
    Long userId,
    Long productId,
    boolean wishlisted,
    String message
) {}
