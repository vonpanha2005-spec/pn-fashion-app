package com.pnfashion.backend.controller;

import com.pnfashion.backend.dto.AddToCartRequest;
import com.pnfashion.backend.dto.CartResponse;
import com.pnfashion.backend.dto.UpdateCartRequest;
import com.pnfashion.backend.exception.BadRequestException;
import com.pnfashion.backend.service.CartService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/cart")
public class CartController {

    private final CartService cartService;

    public CartController(CartService cartService) {
        this.cartService = cartService;
    }

    @GetMapping
    public CartResponse getCart(@RequestParam(name = "userId", defaultValue = "1") Long userId) {
        return cartService.getCart(userId);
    }

    @GetMapping("/{userId}")
    public CartResponse getCartByUserPath(@PathVariable Long userId) {
        return cartService.getCart(userId);
    }

    @PostMapping
    public CartResponse addToCart(@Valid @RequestBody AddToCartRequest request) {
        return cartService.addToCart(request);
    }

    @PutMapping("/{cartItemId}")
    public CartResponse updateCartItem(
        @PathVariable Long cartItemId,
        @Valid @RequestBody UpdateCartRequest request
    ) {
        return cartService.updateQuantity(cartItemId, request.quantity());
    }

    @PutMapping
    public CartResponse updateCartItemBody(@Valid @RequestBody UpdateCartRequest request) {
        if (request.cartItemId() == null) {
            throw new BadRequestException("cartItemId is required");
        }
        return cartService.updateQuantity(request.cartItemId(), request.quantity());
    }

    @DeleteMapping("/{cartItemId}")
    public CartResponse removeCartItem(@PathVariable Long cartItemId) {
        return cartService.removeItem(cartItemId);
    }

    @DeleteMapping
    public CartResponse removeCartItemParam(@RequestParam(name = "cartItemId") Long cartItemId) {
        return cartService.removeItem(cartItemId);
    }
}
