package com.axsos.hakora.dto;

import java.math.BigDecimal;

/**
 * One account (buyer or seller) on the admin users pages. No password or other security data.
 */
public class AdminUserRow {

    private Long id;
    private String fullName;
    private String email;
    private String phone;
    private String role;            // "BUYER" or "SELLER"
    private Long storeId;           // SellerProfile id (sellers only)
    private String storeName;       // business name (sellers only)
    private String sellerType;      // "FARMER" / "HOME_PRODUCER" (sellers only)
    private String sellerTypeLabel; // «مزارع» / «منتج منزلي»
    private String city;            // buyer: default address city; seller: store city; null = none
    private long orderCount;        // buyer: orders placed; seller: orders received
    private long activeOrders;      // PREPARING, READY or OUT_FOR_DELIVERY
    private BigDecimal amount = BigDecimal.ZERO; // buyer: purchases, seller: sales (completed orders)
    private long addressCount;      // buyer: saved addresses
    private long productsOnShow;    // seller: products on show

    /** First letter of the name, for the round avatar. */
    public String getInitial() {
        if (fullName == null || fullName.isBlank()) {
            return "؟";
        }
        return fullName.trim().substring(0, 1);
    }

    /** True for seller accounts. */
    public boolean isSeller() {
        return "SELLER".equals(role);
    }

    /** The user id. */
    public Long getId() {
        return id;
    }

    /** Sets the user id. */
    public void setId(Long id) {
        this.id = id;
    }

    /** The full name. */
    public String getFullName() {
        return fullName;
    }

    /** Sets the full name. */
    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    /** The e-mail. */
    public String getEmail() {
        return email;
    }

    /** Sets the e-mail. */
    public void setEmail(String email) {
        this.email = email;
    }

    /** The phone number. */
    public String getPhone() {
        return phone;
    }

    /** Sets the phone number. */
    public void setPhone(String phone) {
        this.phone = phone;
    }

    /** The role. */
    public String getRole() {
        return role;
    }

    /** Sets the role. */
    public void setRole(String role) {
        this.role = role;
    }

    /** The store id (sellers). */
    public Long getStoreId() {
        return storeId;
    }

    /** Sets the store id. */
    public void setStoreId(Long storeId) {
        this.storeId = storeId;
    }

    /** The store name (sellers). */
    public String getStoreName() {
        return storeName;
    }

    /** Sets the store name. */
    public void setStoreName(String storeName) {
        this.storeName = storeName;
    }

    /** The seller type. */
    public String getSellerType() {
        return sellerType;
    }

    /** Sets the seller type. */
    public void setSellerType(String sellerType) {
        this.sellerType = sellerType;
    }

    /** The seller type in Arabic. */
    public String getSellerTypeLabel() {
        return sellerTypeLabel;
    }

    /** Sets the seller type in Arabic. */
    public void setSellerTypeLabel(String sellerTypeLabel) {
        this.sellerTypeLabel = sellerTypeLabel;
    }

    /** The city, or null. */
    public String getCity() {
        return city;
    }

    /** Sets the city. */
    public void setCity(String city) {
        this.city = city;
    }

    /** Orders placed (buyer) or received (seller). */
    public long getOrderCount() {
        return orderCount;
    }

    /** Sets the order count. */
    public void setOrderCount(long orderCount) {
        this.orderCount = orderCount;
    }

    /** Active orders. */
    public long getActiveOrders() {
        return activeOrders;
    }

    /** Sets the active orders. */
    public void setActiveOrders(long activeOrders) {
        this.activeOrders = activeOrders;
    }

    /** Purchases (buyer) or sales (seller) of completed orders. */
    public BigDecimal getAmount() {
        return amount;
    }

    /** Sets the amount. */
    public void setAmount(BigDecimal amount) {
        this.amount = amount;
    }

    /** Saved addresses (buyer). */
    public long getAddressCount() {
        return addressCount;
    }

    /** Sets the address count. */
    public void setAddressCount(long addressCount) {
        this.addressCount = addressCount;
    }

    /** Products on show (seller). */
    public long getProductsOnShow() {
        return productsOnShow;
    }

    /** Sets the products on show. */
    public void setProductsOnShow(long productsOnShow) {
        this.productsOnShow = productsOnShow;
    }
}
