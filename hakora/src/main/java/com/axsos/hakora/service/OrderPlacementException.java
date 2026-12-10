package com.axsos.hakora.service;

/**
 * Thrown by OrderService.placeOrders when the orders can't be placed
 * (a product is gone, not enough stock, a method the seller no longer offers, …).
 *
 * It is a RuntimeException on purpose: Spring rolls back a @Transactional method when one is thrown,
 * so nothing that was already written in that method (orders, items, stock) stays in the database.
 * The message is shown to the buyer.
 */
public class OrderPlacementException extends RuntimeException {

    public OrderPlacementException(String message) {
        super(message);
    }
}
