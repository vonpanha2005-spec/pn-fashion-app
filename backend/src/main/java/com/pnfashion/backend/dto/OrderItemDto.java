package com.pnfashion.backend.dto;

import java.math.BigDecimal;

public record OrderItemDto(
    Long id,
    Long productId,
    String productName,
    String imageUrl,
    String selectedSize,
    String selectedColor,
    Integer quantity,
    BigDecimal unitPrice,
    BigDecimal lineTotal
) {}
