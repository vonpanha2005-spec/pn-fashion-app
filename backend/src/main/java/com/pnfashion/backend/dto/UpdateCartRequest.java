package com.pnfashion.backend.dto;

import jakarta.validation.constraints.NotNull;

public record UpdateCartRequest(
    Long cartItemId,
    @NotNull(message = "quantity is required") Integer quantity
) {}
