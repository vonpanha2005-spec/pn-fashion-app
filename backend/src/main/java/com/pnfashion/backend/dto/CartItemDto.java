package com.pnfashion.backend.dto;

import java.math.BigDecimal;

public record CartItemDto(
    Long id,
    Long productId,
    String productName,
    String imageUrl,
    BigDecimal unitPrice,
    String selectedSize,
    String selectedColor,
    Integer quantity,
    BigDecimal lineTotal
) {}
