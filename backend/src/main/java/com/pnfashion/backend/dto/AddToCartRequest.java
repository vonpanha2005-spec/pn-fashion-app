package com.pnfashion.backend.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record AddToCartRequest(
    @NotNull(message = "userId is required") Long userId,
    @NotNull(message = "productId is required") Long productId,
    @NotBlank(message = "selectedSize is required") String selectedSize,
    @NotBlank(message = "selectedColor is required") String selectedColor,
    @NotNull(message = "quantity is required") @Min(value = 1, message = "quantity must be at least 1") Integer quantity
) {}
