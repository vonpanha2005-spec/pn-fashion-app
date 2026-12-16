package com.pnfashion.backend.repository;

import com.pnfashion.backend.entity.CartItem;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface CartItemRepository extends JpaRepository<CartItem, Long> {
    List<CartItem> findByUserIdOrderByIdAsc(Long userId);
    Optional<CartItem> findByUserIdAndProductIdAndSelectedSizeAndSelectedColor(
        Long userId, Long productId, String selectedSize, String selectedColor
    );
    void deleteByUserId(Long userId);
}
