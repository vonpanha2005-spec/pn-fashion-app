package com.pnfashion.backend.dto;

import jakarta.validation.constraints.NotNull;

public record WishlistToggleRequest(
    @NotNull(message = "userId is required") Long userId,
    @NotNull(message = "productId is required") Long productId
) {}
