package com.pnfashion.backend.dto;

import java.math.BigDecimal;
import java.util.List;

public record CartResponse(
    Long userId,
    List<CartItemDto> items,
    int totalItemsCount,
    BigDecimal subtotal,
    BigDecimal deliveryFee,
    BigDecimal freeShippingThreshold,
    BigDecimal amountToFreeShipping,
    boolean freeShipping,
    BigDecimal totalAmount
) {}
