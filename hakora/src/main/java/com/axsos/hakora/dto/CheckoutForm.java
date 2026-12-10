package com.axsos.hakora.dto;

import java.util.HashMap;
import java.util.Map;

/**
 * The buyer's checkout choices, kept in the HttpSession between the checkout steps
 * (CheckoutService.FORM_KEY). Nothing here is saved in the database until the orders are placed.
 *
 * One order is created per seller, so the delivery method is chosen per seller:
 *   methods: sellerId -> "DELIVERY" or "PICKUP" (Order.DELIVERY / Order.PICKUP)
 *
 * (The next checkout branches add the address and the delivery instructions here.)
 */
public class CheckoutForm {

    private Map<Long, String> methods = new HashMap<>();

    public CheckoutForm() {
    }

    /** The saved method for this seller, or null if none was chosen yet. */
    public String getMethod(Long sellerId) {
        return methods.get(sellerId);
    }

    public void setMethod(Long sellerId, String method) {
        methods.put(sellerId, method);
    }

    public Map<Long, String> getMethods() { return methods; }
    public void setMethods(Map<Long, String> methods) { this.methods = methods; }
}
