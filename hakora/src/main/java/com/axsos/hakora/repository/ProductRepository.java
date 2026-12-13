package com.axsos.hakora.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.LocalDateTime;
import jakarta.persistence.LockModeType;

import com.axsos.hakora.model.Product;

public interface ProductRepository extends JpaRepository<Product, Long> {

 /** Products whose 24 hours are over and that are not archived yet (the cleanup job handles them). */
    List<Product> findByPublishedAtBeforeAndArchivedFalse(LocalDateTime time);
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
              AND (p.publishedAt IS NULL OR p.publishedAt > :cutoff)
            ORDER BY p.id DESC
            """)
    List<Product> findDisplayable(Pageable pageable, @Param("cutoff") LocalDateTime cutoff);

    @Query("""
            SELECT p FROM Product p
            WHERE p.availability = true
              AND p.name IS NOT NULL AND TRIM(p.name) <> ''
              AND p.price > 0
              AND (p.publishedAt IS NULL OR p.publishedAt > :cutoff)
            ORDER BY p.id DESC
            """)
    List<Product> findListed(@Param("cutoff") LocalDateTime cutoff);

      /** One seller's products, newest first (seller dashboard). */
    List<Product> findBySellerIdOrderByIdDesc(Long sellerId);

    /**
     * Reads one product and LOCKS its row until the transaction ends (SELECT … FOR UPDATE).
     * Used when placing orders: if two buyers order the last pieces at the same moment, the second
     * one waits, then sees the lower stock – so the stock can never go below zero.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT p FROM Product p WHERE p.id = :id")
    Optional<Product> findByIdForUpdate(@Param("id") Long id);
}
