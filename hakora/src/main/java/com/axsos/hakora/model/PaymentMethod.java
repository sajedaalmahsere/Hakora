package com.axsos.hakora.model;

/**
 * How an order is paid. Only cash is supported: there is no online payment and no card data,
 * and an order is never marked as paid.
 *
 * Order.paymentMethod stores the name as text ("CASH_ON_DELIVERY" / "CASH_ON_PICKUP"), the same
 * values as the constants Order.CASH_ON_DELIVERY and Order.CASH_ON_PICKUP.
 * The server always decides it from the fulfillment method (see forFulfillment) – never from the form.
 */
public enum PaymentMethod {
    CASH_ON_DELIVERY, CASH_ON_PICKUP;

    /** The only payment method allowed for a fulfillment method. */
    public static PaymentMethod forFulfillment(FulfillmentMethod method) {
        if (method == FulfillmentMethod.PICKUP) {
            return CASH_ON_PICKUP;
        }
        return CASH_ON_DELIVERY;
    }

    /** Arabic label for the checkout and order pages. */
    public String getLabel() {
        if (this == CASH_ON_PICKUP) {
            return "الدفع نقداً عند الاستلام";
        }
        return "الدفع نقداً عند التوصيل";
    }
}
