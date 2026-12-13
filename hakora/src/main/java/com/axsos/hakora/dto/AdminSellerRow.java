package com.axsos.hakora.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * One store (SellerProfile + its owner) on the admin sellers pages, with its numbers.
 */
public class AdminSellerRow {

    private Long id;                // SellerProfile id
    private Long userId;            // owner's user id
    private String businessName;
    private String ownerName;
    private String ownerEmail;
    private String ownerPhone;
    private String sellerType;      // "FARMER" / "HOME_PRODUCER"
    private String sellerTypeLabel; // «مزارع» / «منتج منزلي»
    private String city;
    private String address;
    private String description;
    private boolean offersDelivery;
    private boolean offersPickup;
    private long productsOnShow;
    private long productsAvailable;
    private long productsNotAvailable;
    private long productsEndingSoon;
    private long orderCount;
    private long activeOrders;
    private long completedOrders;
    private BigDecimal sales = BigDecimal.ZERO;
    private BigDecimal average = BigDecimal.ZERO;
    // Health certificate (home producers only). Status from CertificateService.statusOf: NONE / VALID / SOON / EXPIRED
    private String certificateStatus = "NONE";
    private LocalDate certificateExpiry;     // null = no date given
    private LocalDate certificateUploadedAt;

    /** NONE, VALID, SOON or EXPIRED (always NONE for a farmer). */
    public String getCertificateStatus() {
        return certificateStatus;
    }

    public void setCertificateStatus(String certificateStatus) {
        this.certificateStatus = certificateStatus;
    }

    public LocalDate getCertificateExpiry() {
        return certificateExpiry;
    }

    public void setCertificateExpiry(LocalDate certificateExpiry) {
        this.certificateExpiry = certificateExpiry;
    }

    public LocalDate getCertificateUploadedAt() {
        return certificateUploadedAt;
    }

    public void setCertificateUploadedAt(LocalDate certificateUploadedAt) {
        this.certificateUploadedAt = certificateUploadedAt;
    }

    /** First letter of the store name, for the square. */
    public String getInitial() {
        if (businessName == null || businessName.isBlank()) {
            return "؟";
        }
        return businessName.trim().substring(0, 1);
    }

    /** The SellerProfile id. */
    public Long getId() {
        return id;
    }

    /** Sets the SellerProfile id. */
    public void setId(Long id) {
        this.id = id;
    }

    /** The owner's user id. */
    public Long getUserId() {
        return userId;
    }

    /** Sets the owner's user id. */
    public void setUserId(Long userId) {
        this.userId = userId;
    }

    /** The store name. */
    public String getBusinessName() {
        return businessName;
    }

    /** Sets the store name. */
    public void setBusinessName(String businessName) {
        this.businessName = businessName;
    }

    /** The owner's name. */
    public String getOwnerName() {
        return ownerName;
    }

    /** Sets the owner's name. */
    public void setOwnerName(String ownerName) {
        this.ownerName = ownerName;
    }

    /** The owner's e-mail. */
    public String getOwnerEmail() {
        return ownerEmail;
    }

    /** Sets the owner's e-mail. */
    public void setOwnerEmail(String ownerEmail) {
        this.ownerEmail = ownerEmail;
    }

    /** The owner's phone. */
    public String getOwnerPhone() {
        return ownerPhone;
    }

    /** Sets the owner's phone. */
    public void setOwnerPhone(String ownerPhone) {
        this.ownerPhone = ownerPhone;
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

    /** The store city. */
    public String getCity() {
        return city;
    }

    /** Sets the store city. */
    public void setCity(String city) {
        this.city = city;
    }

    /** The store address. */
    public String getAddress() {
        return address;
    }

    /** Sets the store address. */
    public void setAddress(String address) {
        this.address = address;
    }

    /** The store description. */
    public String getDescription() {
        return description;
    }

    /** Sets the store description. */
    public void setDescription(String description) {
        this.description = description;
    }

    /** True if the store delivers. */
    public boolean isOffersDelivery() {
        return offersDelivery;
    }

    /** Sets offers delivery. */
    public void setOffersDelivery(boolean offersDelivery) {
        this.offersDelivery = offersDelivery;
    }

    /** True if buyers can pick up. */
    public boolean isOffersPickup() {
        return offersPickup;
    }

    /** Sets offers pickup. */
    public void setOffersPickup(boolean offersPickup) {
        this.offersPickup = offersPickup;
    }

    /** Products on show. */
    public long getProductsOnShow() {
        return productsOnShow;
    }

    /** Sets products on show. */
    public void setProductsOnShow(long productsOnShow) {
        this.productsOnShow = productsOnShow;
    }

    /** Products on show that can be bought. */
    public long getProductsAvailable() {
        return productsAvailable;
    }

    /** Sets available products. */
    public void setProductsAvailable(long productsAvailable) {
        this.productsAvailable = productsAvailable;
    }

    /** Products on show that can't be bought now. */
    public long getProductsNotAvailable() {
        return productsNotAvailable;
    }

    /** Sets not available products. */
    public void setProductsNotAvailable(long productsNotAvailable) {
        this.productsNotAvailable = productsNotAvailable;
    }

    /** Products on show with 1–6 hours left. */
    public long getProductsEndingSoon() {
        return productsEndingSoon;
    }

    /** Sets products ending soon. */
    public void setProductsEndingSoon(long productsEndingSoon) {
        this.productsEndingSoon = productsEndingSoon;
    }

    /** Orders received. */
    public long getOrderCount() {
        return orderCount;
    }

    /** Sets orders received. */
    public void setOrderCount(long orderCount) {
        this.orderCount = orderCount;
    }

    /** Active orders. */
    public long getActiveOrders() {
        return activeOrders;
    }

    /** Sets active orders. */
    public void setActiveOrders(long activeOrders) {
        this.activeOrders = activeOrders;
    }

    /** Completed orders. */
    public long getCompletedOrders() {
        return completedOrders;
    }

    /** Sets completed orders. */
    public void setCompletedOrders(long completedOrders) {
        this.completedOrders = completedOrders;
    }

    /** Sales (completed orders). */
    public BigDecimal getSales() {
        return sales;
    }

    /** Sets sales. */
    public void setSales(BigDecimal sales) {
        this.sales = sales;
    }

    /** Average completed order. */
    public BigDecimal getAverage() {
        return average;
    }

    /** Sets the average. */
    public void setAverage(BigDecimal average) {
        this.average = average;
    }
}
