package com.pnfashion.backend.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public record OrderResponse(
    Long id,
    String orderCode,
    Long userId,
    BigDecimal subtotal,
    BigDecimal deliveryFee,
    BigDecimal totalAmount,
    String status,
    LocalDateTime createdAt,
    int itemsCount,
    List<OrderItemDto> items
) {}
