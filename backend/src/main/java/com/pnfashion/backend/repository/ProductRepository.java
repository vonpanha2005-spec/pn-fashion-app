package com.pnfashion.backend.repository;

import com.pnfashion.backend.entity.Product;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface ProductRepository extends JpaRepository<Product, Long> {

    @Query("""
        SELECT p FROM Product p
        WHERE (:categoryId IS NULL OR p.category.id = :categoryId)
          AND (
              :query IS NULL OR :query = ''
              OR LOWER(p.name) LIKE LOWER(CONCAT('%', :query, '%'))
              OR LOWER(p.category.nameKh) LIKE LOWER(CONCAT('%', :query, '%'))
              OR LOWER(COALESCE(p.description, '')) LIKE LOWER(CONCAT('%', :query, '%'))
          )
        ORDER BY p.id ASC
        """)
    List<Product> searchProducts(
        @Param("query") String query,
        @Param("categoryId") Long categoryId
    );
}
