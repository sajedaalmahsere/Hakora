package com.axsos.hakora.dto;

import java.math.BigDecimal;

/**
 * One product on the admin pages (store products table and «منتجات تنتهي قريباً»).
 *
 * lifeState (decided in AdminService):
 *   "show"     on show, more than 6 hours left
 *   "soon"     on show, 1–6 hours left
 *   "old"      on show, old product without a publish date (no 24-hour lifetime)
 *   "waiting"  not archived but expired: the cleanup job removes it at its next run
 *   "archived" expired, kept because it is part of an order
 */
public class AdminProductRow {

    private Long id;
    private String name;
    private String categoryName;
    private BigDecimal price;
    private String unit;
    private Integer quantity;           // null = stock not counted
    private String productionDateAr;
    private String productionDateEn;
    private boolean available;
    private String lifeState;
    private Long hoursLeft;             // from Product.getHoursLeft()
    private String hoursText;           // «باقي 5 ساعات»
    private Long storeId;
    private String storeName;
    private String imageUrl;            // null = no picture (the page shows the first letter)

    /** The product id. */
    public Long getId() {
        return id;
    }

    /** Sets the product id. */
    public void setId(Long id) {
        this.id = id;
    }

    /** The product name. */
    public String getName() {
        return name;
    }

    /** Sets the product name. */
    public void setName(String name) {
        this.name = name;
    }

    /** The category name, or null. */
    public String getCategoryName() {
        return categoryName;
    }

    /** Sets the category name. */
    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }

    /** The price. */
    public BigDecimal getPrice() {
        return price;
    }

    /** Sets the price. */
    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    /** The unit, e.g. «كيلو». */
    public String getUnit() {
        return unit;
    }

    /** Sets the unit. */
    public void setUnit(String unit) {
        this.unit = unit;
    }

    /** The quantity, or null. */
    public Integer getQuantity() {
        return quantity;
    }

    /** Sets the quantity. */
    public void setQuantity(Integer quantity) {
        this.quantity = quantity;
    }

    /** Production date in Arabic. */
    public String getProductionDateAr() {
        return productionDateAr;
    }

    /** Sets the Arabic production date. */
    public void setProductionDateAr(String productionDateAr) {
        this.productionDateAr = productionDateAr;
    }

    /** Production date in English. */
    public String getProductionDateEn() {
        return productionDateEn;
    }

    /** Sets the English production date. */
    public void setProductionDateEn(String productionDateEn) {
        this.productionDateEn = productionDateEn;
    }

    /** True when it can be bought (availability on and stock not 0). */
    public boolean isAvailable() {
        return available;
    }

    /** Sets available. */
    public void setAvailable(boolean available) {
        this.available = available;
    }

    /** show / soon / old / waiting / archived. */
    public String getLifeState() {
        return lifeState;
    }

    /** Sets the life state. */
    public void setLifeState(String lifeState) {
        this.lifeState = lifeState;
    }

    /** Hours left, or null. */
    public Long getHoursLeft() {
        return hoursLeft;
    }

    /** Sets the hours left. */
    public void setHoursLeft(Long hoursLeft) {
        this.hoursLeft = hoursLeft;
    }

    /** The Arabic "hours left" text. */
    public String getHoursText() {
        return hoursText;
    }

    /** Sets the hours text. */
    public void setHoursText(String hoursText) {
        this.hoursText = hoursText;
    }

    /** The store (SellerProfile) id. */
    public Long getStoreId() {
        return storeId;
    }

    /** Sets the store id. */
    public void setStoreId(Long storeId) {
        this.storeId = storeId;
    }

    /** The store name. */
    public String getStoreName() {
        return storeName;
    }

    /** Sets the store name. */
    public void setStoreName(String storeName) {
        this.storeName = storeName;
    }

    /** The picture path (e.g. /uploads/products/x.jpg), or null. */
    public String getImageUrl() {
        return imageUrl;
    }

    /** Sets the picture path. */
    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    /** The first letter of the name (shown when there is no picture). */
    public String getInitial() {
        if (name == null || name.isBlank()) {
            return "؟";
        }
        return name.trim().substring(0, 1);
    }
}
