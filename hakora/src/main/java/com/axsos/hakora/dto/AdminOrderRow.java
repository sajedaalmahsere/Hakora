package com.axsos.hakora.dto;

import java.math.BigDecimal;

/**
 * One order in the admin order tables (only what the table shows – no entity is sent to the JSP).
 */
public class AdminOrderRow {

    private Long id;
    private Long buyerId;          // null if the buyer account is gone
    private String buyerName;
    private Long sellerId;         // SellerProfile id (store page link), null if unknown
    private String sellerName;     // business name
    private String dateAr;         // "13 ديسمبر 2026"
    private String dateEn;         // "13 Dec 2026"
    private boolean pickup;        // true = the buyer picks it up, false = delivery
    private boolean payOnPickup;   // true = cash on pickup, false = cash on delivery
    private BigDecimal total = BigDecimal.ZERO;
    private int itemCount;         // number of products (order lines) in the order
    private String status;         // e.g. "PREPARING" (chooses the chip colour)
    private String statusLabel;    // from OrderStatus.label(pickup)

    /** The order number. */
    public Long getId() {
        return id;
    }

    /** Sets the order number. */
    public void setId(Long id) {
        this.id = id;
    }

    /** The buyer's user id. */
    public Long getBuyerId() {
        return buyerId;
    }

    /** Sets the buyer's user id. */
    public void setBuyerId(Long buyerId) {
        this.buyerId = buyerId;
    }

    /** The buyer's full name. */
    public String getBuyerName() {
        return buyerName;
    }

    /** Sets the buyer's full name. */
    public void setBuyerName(String buyerName) {
        this.buyerName = buyerName;
    }

    /** The store's SellerProfile id. */
    public Long getSellerId() {
        return sellerId;
    }

    /** Sets the store's SellerProfile id. */
    public void setSellerId(Long sellerId) {
        this.sellerId = sellerId;
    }

    /** The store name. */
    public String getSellerName() {
        return sellerName;
    }

    /** Sets the store name. */
    public void setSellerName(String sellerName) {
        this.sellerName = sellerName;
    }

    /** The date in Arabic. */
    public String getDateAr() {
        return dateAr;
    }

    /** Sets the date in Arabic. */
    public void setDateAr(String dateAr) {
        this.dateAr = dateAr;
    }

    /** The date in English. */
    public String getDateEn() {
        return dateEn;
    }

    /** Sets the date in English. */
    public void setDateEn(String dateEn) {
        this.dateEn = dateEn;
    }

    /** True for pickup orders. */
    public boolean isPickup() {
        return pickup;
    }

    /** Sets pickup (true) or delivery (false). */
    public void setPickup(boolean pickup) {
        this.pickup = pickup;
    }

    /** True when the buyer pays cash on pickup (false = cash on delivery). */
    public boolean isPayOnPickup() {
        return payOnPickup;
    }

    /** Sets the payment: cash on pickup (true) or on delivery (false). */
    public void setPayOnPickup(boolean payOnPickup) {
        this.payOnPickup = payOnPickup;
    }

    /** The order total. */
    public BigDecimal getTotal() {
        return total;
    }

    /** Sets the order total. */
    public void setTotal(BigDecimal total) {
        this.total = total;
    }

    /** Number of products in the order. */
    public int getItemCount() {
        return itemCount;
    }

    /** Sets the number of products. */
    public void setItemCount(int itemCount) {
        this.itemCount = itemCount;
    }

    /** The status name. */
    public String getStatus() {
        return status;
    }

    /** Sets the status name. */
    public void setStatus(String status) {
        this.status = status;
    }

    /** The Arabic status label. */
    public String getStatusLabel() {
        return statusLabel;
    }

    /** Sets the Arabic status label. */
    public void setStatusLabel(String statusLabel) {
        this.statusLabel = statusLabel;
    }
}
