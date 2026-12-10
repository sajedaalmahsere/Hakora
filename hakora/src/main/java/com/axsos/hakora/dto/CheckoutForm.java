package com.axsos.hakora.dto;

import java.util.HashMap;
import java.util.Map;

/**
 * The buyer's checkout choices, kept in the HttpSession between the checkout steps
 * (CheckoutService.FORM_KEY). Nothing here is saved in the database until the orders are placed.
 *
 *   methods      – sellerId -> "DELIVERY" or "PICKUP" (Order.DELIVERY / Order.PICKUP),
 *                  because one order is created per seller
 *   addressId    – the buyer's address for all delivery orders (null when every order is pickup)
 *   instructions – «تعليمات التوصيل لهذا الطلب (اختياري)», at most 200 characters
 *   payments     – sellerId -> "CASH_ON_DELIVERY" or "CASH_ON_PICKUP" (step ٣). The server decides it
 *                  from the method; it is saved only after the buyer confirmed step ٣.
 */
public class CheckoutForm {

    /** Most characters allowed in the delivery instructions. */
    public static final int MAX_INSTRUCTIONS = 200;

    private Map<Long, String> methods = new HashMap<>();
    private Long addressId;
    private String instructions;
    private Map<Long, String> payments = new HashMap<>();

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

    public Long getAddressId() { return addressId; }
    public void setAddressId(Long addressId) { this.addressId = addressId; }

    public String getInstructions() { return instructions; }
    public void setInstructions(String instructions) { this.instructions = instructions; }

    public Map<Long, String> getPayments() { return payments; }
    public void setPayments(Map<Long, String> payments) { this.payments = payments; }
}
