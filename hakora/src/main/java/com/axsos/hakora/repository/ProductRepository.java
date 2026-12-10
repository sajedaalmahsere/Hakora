package com.axsos.hakora.repository;

import java.util.List;

import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import com.axsos.hakora.model.Product;

public interface ProductRepository extends JpaRepository<Product, Long> {

    /**
     * Newest products that can actually be shown and bought:
     * marked available, in stock (or stock not tracked), with a name and a positive price.
     */
    @Query("""
            SELECT p FROM Product p
            WHERE p.availability = true
              AND p.name IS NOT NULL AND TRIM(p.name) <> ''
              AND p.price > 0
              AND (p.quantity IS NULL OR p.quantity > 0)
            ORDER BY p.id DESC
            """)
    List<Product> findDisplayable(Pageable pageable);

    /**
     * Products page: every product the seller has marked as available, newest first.
     * Products with quantity 0 are included – the card shows them as «غير متوفر»
     * and the page's «المتوفر فقط» filter can hide them.
     */
    @Query("""
            SELECT p FROM Product p
            WHERE p.availability = true
              AND p.name IS NOT NULL AND TRIM(p.name) <> ''
              AND p.price > 0
            ORDER BY p.id DESC
            """)
    List<Product> findListed();

      /** One seller's products, newest first (seller dashboard). */
    List<Product> findBySellerIdOrderByIdDesc(Long sellerId);
}
