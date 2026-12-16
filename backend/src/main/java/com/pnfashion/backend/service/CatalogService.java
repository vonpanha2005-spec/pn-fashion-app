package com.pnfashion.backend.service;

import com.pnfashion.backend.dto.CategoryDto;
import com.pnfashion.backend.dto.ColorOptionDto;
import com.pnfashion.backend.dto.ProductDto;
import com.pnfashion.backend.entity.Category;
import com.pnfashion.backend.entity.Product;
import com.pnfashion.backend.exception.BadRequestException;
import com.pnfashion.backend.exception.ResourceNotFoundException;
import com.pnfashion.backend.repository.CategoryRepository;
import com.pnfashion.backend.repository.ProductRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Arrays;
import java.util.Comparator;
import java.util.List;

@Service
@Transactional(readOnly = true)
public class CatalogService {

    private final CategoryRepository categoryRepository;
    private final ProductRepository productRepository;

    public CatalogService(CategoryRepository categoryRepository, ProductRepository productRepository) {
        this.categoryRepository = categoryRepository;
        this.productRepository = productRepository;
    }

    public List<CategoryDto> getAllCategories() {
        return categoryRepository.findAll().stream()
            .sorted(Comparator.comparing(Category::getId))
            .map(this::toCategoryDto)
            .toList();
    }

    public List<ProductDto> getProducts(String query, Long categoryId, String sortBy) {
        String normalizedQuery = (query == null || query.isBlank()) ? null : query.trim();
        List<Product> products = productRepository.searchProducts(normalizedQuery, categoryId);

        if ("low-high".equalsIgnoreCase(sortBy)) {
            products.sort(Comparator.comparing(Product::getPrice));
        } else if ("high-low".equalsIgnoreCase(sortBy)) {
            products.sort(Comparator.comparing(Product::getPrice).reversed());
        } else if ("discount".equalsIgnoreCase(sortBy)) {
            products.sort(Comparator.comparing(Product::getDiscountPercent, Comparator.nullsLast(Comparator.reverseOrder())));
        } else if ("popular".equalsIgnoreCase(sortBy)) {
            products.sort(
                Comparator.comparing(Product::getIsPopular, Comparator.nullsLast(Comparator.reverseOrder()))
                    .thenComparing(Product::getRating, Comparator.nullsLast(Comparator.reverseOrder()))
            );
        }

        return products.stream().map(this::toProductDto).toList();
    }

    public ProductDto getProductById(Long id) {
        Product product = productRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + id));
        return toProductDto(product);
    }

    @Transactional
    public CategoryDto createCategory(String name, String iconUrl) {
        if (name == null || name.isBlank()) {
            throw new BadRequestException("Category name is required");
        }
        Category cat = new Category(
            name.trim(),
            (iconUrl != null && !iconUrl.isBlank()) ? iconUrl.trim() : "assets/images/cat_tshirt.png"
        );
        return toCategoryDto(categoryRepository.save(cat));
    }

    @Transactional
    public CategoryDto updateCategory(Long id, String name, String iconUrl) {
        Category cat = categoryRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Category not found with id: " + id));
        if (name != null && !name.isBlank()) cat.setNameKh(name.trim());
        if (iconUrl != null && !iconUrl.isBlank()) cat.setIconUrl(iconUrl.trim());
        return toCategoryDto(categoryRepository.save(cat));
    }

    @Transactional
    public void deleteCategory(Long id) {
        Category cat = categoryRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Category not found with id: " + id));
        categoryRepository.delete(cat);
    }

    @Transactional
    public ProductDto createProduct(
        Long categoryId, String name, String description, BigDecimal price, BigDecimal originalPrice,
        Integer discountPercent, String imageUrl, String sizes, String colors, Boolean isPopular
    ) {
        if (name == null || name.isBlank() || price == null || categoryId == null) {
            throw new BadRequestException("Category, name, and price are required");
        }
        Category cat = categoryRepository.findById(categoryId)
            .orElseThrow(() -> new ResourceNotFoundException("Category not found with id: " + categoryId));
        Product p = new Product();
        p.setCategory(cat);
        p.setName(name.trim());
        p.setDescription(description != null ? description.trim() : "Premium fashion item by PN-Fashion.");
        p.setPrice(price.setScale(2, RoundingMode.HALF_UP));
        BigDecimal orig = (originalPrice != null && originalPrice.compareTo(price) >= 0) ? originalPrice : price;
        p.setOriginalPrice(orig.setScale(2, RoundingMode.HALF_UP));
        int disc = discountPercent != null ? discountPercent : (orig.compareTo(BigDecimal.ZERO) > 0
            ? orig.subtract(price).multiply(BigDecimal.valueOf(100)).divide(orig, 0, RoundingMode.HALF_UP).intValue()
            : 0);
        p.setDiscountPercent(Math.max(0, disc));
        p.setRating(4.8);
        p.setReviewCount(12);
        p.setImageUrl((imageUrl != null && !imageUrl.isBlank()) ? imageUrl.trim() : "assets/images/prod_la.png");
        p.setSizes((sizes != null && !sizes.isBlank()) ? sizes.trim() : "S,M,L,XL");
        p.setColors((colors != null && !colors.isBlank()) ? colors.trim() : "Black:#18181B,White:#F9FAFB");
        p.setIsPopular(isPopular != null ? isPopular : true);
        return toProductDto(productRepository.save(p));
    }

    @Transactional
    public ProductDto updateProduct(
        Long id, Long categoryId, String name, String description, BigDecimal price, BigDecimal originalPrice,
        Integer discountPercent, String imageUrl, String sizes, String colors, Boolean isPopular
    ) {
        Product p = productRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + id));
        if (categoryId != null) {
            Category cat = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new ResourceNotFoundException("Category not found with id: " + categoryId));
            p.setCategory(cat);
        }
        if (name != null && !name.isBlank()) p.setName(name.trim());
        if (description != null) p.setDescription(description.trim());
        if (price != null) p.setPrice(price.setScale(2, RoundingMode.HALF_UP));
        if (originalPrice != null) p.setOriginalPrice(originalPrice.setScale(2, RoundingMode.HALF_UP));
        if (discountPercent != null) p.setDiscountPercent(Math.max(0, discountPercent));
        if (imageUrl != null && !imageUrl.isBlank()) p.setImageUrl(imageUrl.trim());
        if (sizes != null && !sizes.isBlank()) p.setSizes(sizes.trim());
        if (colors != null && !colors.isBlank()) p.setColors(colors.trim());
        if (isPopular != null) p.setIsPopular(isPopular);
        return toProductDto(productRepository.save(p));
    }

    @Transactional
    public void deleteProduct(Long id) {
        Product p = productRepository.findById(id)
            .orElseThrow(() -> new ResourceNotFoundException("Product not found with id: " + id));
        productRepository.delete(p);
    }

    public CategoryDto toCategoryDto(Category category) {
        return new CategoryDto(category.getId(), category.getNameKh(), category.getIconUrl());
    }

    public ProductDto toProductDto(Product product) {
        return new ProductDto(
            product.getId(),
            product.getCategory().getId(),
            product.getCategory().getNameKh(),
            product.getName(),
            product.getDescription(),
            product.getPrice(),
            product.getOriginalPrice(),
            product.getDiscountPercent(),
            product.getRating(),
            product.getReviewCount(),
            product.getImageUrl(),
            parseSizes(product.getSizes()),
            parseColors(product.getColors()),
            product.getIsPopular()
        );
    }

    private List<String> parseSizes(String sizes) {
        if (sizes == null || sizes.isBlank()) {
            return List.of();
        }
        return Arrays.stream(sizes.split(","))
            .map(String::trim)
            .filter(s -> !s.isEmpty())
            .toList();
    }

    private List<ColorOptionDto> parseColors(String colors) {
        if (colors == null || colors.isBlank()) {
            return List.of();
        }
        return Arrays.stream(colors.split(","))
            .map(String::trim)
            .filter(entry -> entry.contains(":"))
            .map(entry -> {
                String[] parts = entry.split(":", 2);
                return new ColorOptionDto(parts[0].trim(), parts[1].trim());
            })
            .toList();
    }
}
