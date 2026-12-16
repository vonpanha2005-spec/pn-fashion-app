package com.pnfashion.backend.service;

import com.pnfashion.backend.dto.AddToCartRequest;
import com.pnfashion.backend.dto.CartItemDto;
import com.pnfashion.backend.dto.CartResponse;
import com.pnfashion.backend.entity.CartItem;
import com.pnfashion.backend.entity.Product;
import com.pnfashion.backend.entity.User;
import com.pnfashion.backend.exception.ResourceNotFoundException;
import com.pnfashion.backend.repository.CartItemRepository;
import com.pnfashion.backend.repository.ProductRepository;
import com.pnfashion.backend.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;

@Service
@Transactional
public class CartService {

    private final CartItemRepository cartItemRepository;
    private final UserRepository userRepository;
    private final ProductRepository productRepository;

    public CartService(
        CartItemRepository cartItemRepository,
        UserRepository userRepository,
        ProductRepository productRepository
    ) {
        this.cartItemRepository = cartItemRepository;
        this.userRepository = userRepository;
        this.productRepository = productRepository;
    }

    @Transactional(readOnly = true)
    public CartResponse getCart(Long userId) {
        ensureUserExists(userId);
        List<CartItem> entities = cartItemRepository.findByUserIdOrderByIdAsc(userId);

        List<CartItemDto> items = entities.stream().map(this::toDto).toList();
        int totalItemsCount = entities.stream().mapToInt(CartItem::getQuantity).sum();
        BigDecimal subtotal = items.stream()
            .map(CartItemDto::lineTotal)
            .reduce(PricingUtils.ZERO, BigDecimal::add)
            .setScale(2, RoundingMode.HALF_UP);

        BigDecimal deliveryFee = PricingUtils.calculateDeliveryFee(subtotal);
        BigDecimal amountToFree = PricingUtils.calculateAmountToFreeShipping(subtotal);
        boolean isFreeShipping = deliveryFee.compareTo(BigDecimal.ZERO) == 0;
        BigDecimal totalAmount = subtotal.add(deliveryFee).setScale(2, RoundingMode.HALF_UP);

        return new CartResponse(
            userId,
            items,
            totalItemsCount,
            subtotal,
            deliveryFee,
            PricingUtils.FREE_SHIPPING_THRESHOLD,
            amountToFree,
            isFreeShipping,
            totalAmount
        );
    }

    public CartResponse addToCart(AddToCartRequest request) {
        User user = ensureUserExists(request.userId());
        Product product = productRepository.findById(request.productId())
            .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + request.productId()));

        CartItem item = cartItemRepository
            .findByUserIdAndProductIdAndSelectedSizeAndSelectedColor(
                request.userId(),
                request.productId(),
                request.selectedSize().trim(),
                request.selectedColor().trim()
            )
            .map(existing -> {
                existing.setQuantity(existing.getQuantity() + request.quantity());
                return existing;
            })
            .orElseGet(() -> new CartItem(
                user,
                product,
                request.selectedSize().trim(),
                request.selectedColor().trim(),
                request.quantity()
            ));

        cartItemRepository.save(item);
        return getCart(request.userId());
    }

    public CartResponse updateQuantity(Long cartItemId, int quantity) {
        CartItem item = cartItemRepository.findById(cartItemId)
            .orElseThrow(() -> new ResourceNotFoundException("Cart item not found with id: " + cartItemId));

        Long userId = item.getUser().getId();
        if (quantity <= 0) {
            cartItemRepository.delete(item);
        } else {
            item.setQuantity(quantity);
            cartItemRepository.save(item);
        }
        return getCart(userId);
    }

    public CartResponse removeItem(Long cartItemId) {
        CartItem item = cartItemRepository.findById(cartItemId)
            .orElseThrow(() -> new ResourceNotFoundException("Cart item not found with id: " + cartItemId));
        Long userId = item.getUser().getId();
        cartItemRepository.delete(item);
        return getCart(userId);
    }

    private CartItemDto toDto(CartItem item) {
        Product p = item.getProduct();
        BigDecimal lineTotal = p.getPrice()
            .multiply(BigDecimal.valueOf(item.getQuantity()))
            .setScale(2, RoundingMode.HALF_UP);
        return new CartItemDto(
            item.getId(),
            p.getId(),
            p.getName(),
            p.getImageUrl(),
            p.getPrice(),
            item.getSelectedSize(),
            item.getSelectedColor(),
            item.getQuantity(),
            lineTotal
        );
    }

    private User ensureUserExists(Long userId) {
        return userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + userId));
    }
}
