package com.axsos.hakora.model;

/**
 * How the buyer gets one seller's order: the seller delivers it, or the buyer picks it up.
 *
 * Order.fulfillmentMethod stores the name as text ("DELIVERY" / "PICKUP"), the same values as the
 * constants Order.DELIVERY and Order.PICKUP that the order pages already use.
 * Save it with method.name(); read it back with FulfillmentMethod.valueOf(text).
 */
public enum FulfillmentMethod {
    DELIVERY, PICKUP;

    /** Arabic label for the checkout and order pages. */
    public String getLabel() {
        if (this == PICKUP) {
            return "استلام من البائع";
        }
        return "توصيل";
    }
}
