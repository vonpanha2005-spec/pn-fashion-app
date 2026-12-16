package com.pnfashion.backend.service;

import com.pnfashion.backend.dto.ProductDto;
import com.pnfashion.backend.dto.WishlistToggleResponse;
import com.pnfashion.backend.entity.Product;
import com.pnfashion.backend.entity.User;
import com.pnfashion.backend.entity.Wishlist;
import com.pnfashion.backend.exception.ResourceNotFoundException;
import com.pnfashion.backend.repository.ProductRepository;
import com.pnfashion.backend.repository.UserRepository;
import com.pnfashion.backend.repository.WishlistRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@Transactional
public class WishlistService {

    private final WishlistRepository wishlistRepository;
    private final UserRepository userRepository;
    private final ProductRepository productRepository;
    private final CatalogService catalogService;

    public WishlistService(
        WishlistRepository wishlistRepository,
        UserRepository userRepository,
        ProductRepository productRepository,
        CatalogService catalogService
    ) {
        this.wishlistRepository = wishlistRepository;
        this.userRepository = userRepository;
        this.productRepository = productRepository;
        this.catalogService = catalogService;
    }

    @Transactional(readOnly = true)
    public List<ProductDto> getWishlistByUser(Long userId) {
        ensureUserExists(userId);
        return wishlistRepository.findByUserIdOrderByIdDesc(userId).stream()
            .map(w -> catalogService.toProductDto(w.getProduct()))
            .toList();
    }

    public WishlistToggleResponse toggleWishlist(Long userId, Long productId) {
        User user = ensureUserExists(userId);
        Product product = productRepository.findById(productId)
            .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + productId));

        Optional<Wishlist> existing = wishlistRepository.findByUserIdAndProductId(userId, productId);
        if (existing.isPresent()) {
            wishlistRepository.delete(existing.get());
            return new WishlistToggleResponse(userId, productId, false, "បានដកចេញពីចំណូលចិត្ត");
        }

        wishlistRepository.save(new Wishlist(user, product));
        return new WishlistToggleResponse(userId, productId, true, "បានរក្សាទុកក្នុងចំណូលចិត្ត ♥");
    }

    public void removeFromWishlist(Long userId, Long productId) {
        ensureUserExists(userId);
        wishlistRepository.deleteByUserIdAndProductId(userId, productId);
    }

    private User ensureUserExists(Long userId) {
        return userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + userId));
    }
}
