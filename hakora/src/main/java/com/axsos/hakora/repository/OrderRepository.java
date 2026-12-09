package com.axsos.hakora.repository;

import java.util.List;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import org.springframework.data.repository.CrudRepository;

import com.axsos.hakora.model.Order;

public interface OrderRepository extends CrudRepository<Order, Long> {

    /** A buyer's orders, newest first. */
    List<Order> findByCustomerIdOrderByCreatedAtDesc(Long customerId);

    /** Orders that point to an address (needed before deleting that address). */
    List<Order> findByAddressId(Long addressId);

        /** Orders that contain this seller's products, newest first. */
    @Query("""
            SELECT DISTINCT o FROM Order o JOIN o.orderItems i
            WHERE i.product.seller.id = :sellerId
            ORDER BY o.createdAt DESC
            """)
    List<Order> findAllForSeller(@Param("sellerId") Long sellerId);

    /** How many of this seller's orders have the given status (e.g. "PENDING"). */
    @Query("""
            SELECT COUNT(DISTINCT o) FROM Order o JOIN o.orderItems i
            WHERE i.product.seller.id = :sellerId AND o.orderStatus = :status
            """)
    long countBySellerAndStatus(@Param("sellerId") Long sellerId, @Param("status") String status);

    /** True when the product is part of any order (such a product can't be deleted). */
    boolean existsByOrderItems_Product_Id(Long productId);
}
