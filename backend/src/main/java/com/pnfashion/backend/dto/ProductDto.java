package com.pnfashion.backend.dto;

import java.math.BigDecimal;
import java.util.List;

public record ProductDto(
    Long id,
    Long categoryId,
    String categoryNameKh,
    String name,
    String description,
    BigDecimal price,
    BigDecimal originalPrice,
    Integer discountPercent,
    Double rating,
    Integer reviewCount,
    String imageUrl,
    List<String> sizes,
    List<ColorOptionDto> colors,
    Boolean isPopular
) {}
