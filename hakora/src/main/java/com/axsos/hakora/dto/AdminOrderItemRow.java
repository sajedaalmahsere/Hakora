package com.axsos.hakora.dto;

import java.math.BigDecimal;

/**
 * One line of «المنتجات في الطلب» on the admin order page.
 * The prices are the ones SAVED in the order (OrderItem.unitPrice / subtotal), never today's product price.
 */
public class AdminOrderItemRow {

    private String name;          // null when the product is gone (the page shows «منتج محذوف»)
    private boolean deleted;      // true = the product no longer exists
    private boolean archived;     // true = the product is archived (expired, kept for this order)
    private Integer quantity;
    private BigDecimal unitPrice;
    private BigDecimal subtotal;

    /** The product name, or null when the product is gone. */
    public String getName() {
        return name;
    }

    /** Sets the product name. */
    public void setName(String name) {
        this.name = name;
    }

    /** True when the product no longer exists. */
    public boolean isDeleted() {
        return deleted;
    }

    /** Sets whether the product is gone. */
    public void setDeleted(boolean deleted) {
        this.deleted = deleted;
    }

    /** True when the product is archived. */
    public boolean isArchived() {
        return archived;
    }

    /** Sets whether the product is archived. */
    public void setArchived(boolean archived) {
        this.archived = archived;
    }

    /** How many were ordered. */
    public Integer getQuantity() {
        return quantity;
    }

    /** Sets how many were ordered. */
    public void setQuantity(Integer quantity) {
        this.quantity = quantity;
    }

    /** The price of one, saved when the order was placed. */
    public BigDecimal getUnitPrice() {
        return unitPrice;
    }

    /** Sets the saved price of one. */
    public void setUnitPrice(BigDecimal unitPrice) {
        this.unitPrice = unitPrice;
    }

    /** quantity × unit price, saved when the order was placed. */
    public BigDecimal getSubtotal() {
        return subtotal;
    }

    /** Sets the saved line total. */
    public void setSubtotal(BigDecimal subtotal) {
        this.subtotal = subtotal;
    }
}
