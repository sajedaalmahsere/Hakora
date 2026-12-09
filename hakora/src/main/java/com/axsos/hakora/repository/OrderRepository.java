package com.axsos.hakora.repository;

import java.util.List;

import org.springframework.data.repository.CrudRepository;

import com.axsos.hakora.model.Order;

public interface OrderRepository extends CrudRepository<Order, Long> {

    /** A buyer's orders, newest first. */
    List<Order> findByCustomerIdOrderByCreatedAtDesc(Long customerId);

    /** Orders that point to an address (needed before deleting that address). */
    List<Order> findByAddressId(Long addressId);
}
