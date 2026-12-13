package com.axsos.hakora.dto;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

/**
 * Everything the admin order page (/admin/orders/{id}) shows. Filled in AdminService.getOrderDetail().
 * Only fields that exist on Order, its customer (User), its store (SellerProfile) and its OrderItems.
 */
public class AdminOrderDetail {

    private Long id;
    private String dateAr;            // "13 ديسمبر 2026"
    private String dateEn;            // "13 Dec 2026"
    private String time;              // "14:05"
    private String status;            // e.g. "READY"
    private String statusLabel;       // OrderStatus.label(pickup)
    private boolean pickup;
    private boolean payOnPickup;      // cash on pickup (true) or cash on delivery (false)
    private BigDecimal total = BigDecimal.ZERO;   // Order.totalPrice
    private List<OrderStep> steps = new ArrayList<>();   // empty for a cancelled order

    // the buyer
    private Long buyerId;
    private String buyerName;
    private String buyerEmail;
    private String buyerPhone;

    // the store
    private Long storeId;
    private String storeName;
    private String ownerName;
    private String ownerPhone;
    private String storeCity;
    private String storeAddress;

    // delivery (saved on the order)
    private String recipientName;
    private String recipientPhone;
    private String deliveryCity;
    private String deliveryStreet;
    private String deliveryDetails;
    private String deliveryInstructions;

    private List<AdminOrderItemRow> items = new ArrayList<>();

    /** True for a cancelled order (the page shows the red box instead of the tracker). */
    public boolean isCancelled() {
        return "CANCELLED".equals(status);
    }

    /** True when at least one delivery field is filled. */
    public boolean isHasDeliveryInfo() {
        return filled(recipientName) || filled(recipientPhone) || filled(deliveryCity)
                || filled(deliveryStreet) || filled(deliveryDetails) || filled(deliveryInstructions);
    }

    /** True when text is not null and not only spaces. */
    private boolean filled(String text) {
        return text != null && !text.isBlank();
    }

    /** The order number. */
    public Long getId() {
        return id;
    }

    /** Sets the order number. */
    public void setId(Long id) {
        this.id = id;
    }

    /** The order date in Arabic. */
    public String getDateAr() {
        return dateAr;
    }

    /** Sets the Arabic date. */
    public void setDateAr(String dateAr) {
        this.dateAr = dateAr;
    }

    /** The order date in English. */
    public String getDateEn() {
        return dateEn;
    }

    /** Sets the English date. */
    public void setDateEn(String dateEn) {
        this.dateEn = dateEn;
    }

    /** The order time, e.g. "14:05". */
    public String getTime() {
        return time;
    }

    /** Sets the time. */
    public void setTime(String time) {
        this.time = time;
    }

    /** The status name, e.g. "READY". */
    public String getStatus() {
        return status;
    }

    /** Sets the status name. */
    public void setStatus(String status) {
        this.status = status;
    }

    /** The Arabic status text. */
    public String getStatusLabel() {
        return statusLabel;
    }

    /** Sets the Arabic status text. */
    public void setStatusLabel(String statusLabel) {
        this.statusLabel = statusLabel;
    }

    /** True = pickup, false = delivery. */
    public boolean isPickup() {
        return pickup;
    }

    /** Sets pickup or delivery. */
    public void setPickup(boolean pickup) {
        this.pickup = pickup;
    }

    /** True = cash on pickup, false = cash on delivery. */
    public boolean isPayOnPickup() {
        return payOnPickup;
    }

    /** Sets the cash method. */
    public void setPayOnPickup(boolean payOnPickup) {
        this.payOnPickup = payOnPickup;
    }

    /** The saved order total. */
    public BigDecimal getTotal() {
        return total;
    }

    /** Sets the order total. */
    public void setTotal(BigDecimal total) {
        this.total = total;
    }

    /** The tracker steps (empty for a cancelled order). */
    public List<OrderStep> getSteps() {
        return steps;
    }

    /** Sets the tracker steps. */
    public void setSteps(List<OrderStep> steps) {
        this.steps = steps;
    }

    /** The buyer's user id (link to /admin/users/{id}). */
    public Long getBuyerId() {
        return buyerId;
    }

    /** Sets the buyer's user id. */
    public void setBuyerId(Long buyerId) {
        this.buyerId = buyerId;
    }

    /** The buyer's name. */
    public String getBuyerName() {
        return buyerName;
    }

    /** Sets the buyer's name. */
    public void setBuyerName(String buyerName) {
        this.buyerName = buyerName;
    }

    /** The buyer's e-mail. */
    public String getBuyerEmail() {
        return buyerEmail;
    }

    /** Sets the buyer's e-mail. */
    public void setBuyerEmail(String buyerEmail) {
        this.buyerEmail = buyerEmail;
    }

    /** The buyer's phone. */
    public String getBuyerPhone() {
        return buyerPhone;
    }

    /** Sets the buyer's phone. */
    public void setBuyerPhone(String buyerPhone) {
        this.buyerPhone = buyerPhone;
    }

    /** The store id (link to /admin/sellers/{id}), or null. */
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

    /** The store owner's name. */
    public String getOwnerName() {
        return ownerName;
    }

    /** Sets the owner's name. */
    public void setOwnerName(String ownerName) {
        this.ownerName = ownerName;
    }

    /** The store owner's phone. */
    public String getOwnerPhone() {
        return ownerPhone;
    }

    /** Sets the owner's phone. */
    public void setOwnerPhone(String ownerPhone) {
        this.ownerPhone = ownerPhone;
    }

    /** The store city (pickup orders). */
    public String getStoreCity() {
        return storeCity;
    }

    /** Sets the store city. */
    public void setStoreCity(String storeCity) {
        this.storeCity = storeCity;
    }

    /** The store address (pickup orders). */
    public String getStoreAddress() {
        return storeAddress;
    }

    /** Sets the store address. */
    public void setStoreAddress(String storeAddress) {
        this.storeAddress = storeAddress;
    }

    /** Who receives the delivery. */
    public String getRecipientName() {
        return recipientName;
    }

    /** Sets who receives the delivery. */
    public void setRecipientName(String recipientName) {
        this.recipientName = recipientName;
    }

    /** The recipient's phone. */
    public String getRecipientPhone() {
        return recipientPhone;
    }

    /** Sets the recipient's phone. */
    public void setRecipientPhone(String recipientPhone) {
        this.recipientPhone = recipientPhone;
    }

    /** The delivery city. */
    public String getDeliveryCity() {
        return deliveryCity;
    }

    /** Sets the delivery city. */
    public void setDeliveryCity(String deliveryCity) {
        this.deliveryCity = deliveryCity;
    }

    /** The delivery street. */
    public String getDeliveryStreet() {
        return deliveryStreet;
    }

    /** Sets the delivery street. */
    public void setDeliveryStreet(String deliveryStreet) {
        this.deliveryStreet = deliveryStreet;
    }

    /** More details of the delivery address. */
    public String getDeliveryDetails() {
        return deliveryDetails;
    }

    /** Sets the address details. */
    public void setDeliveryDetails(String deliveryDetails) {
        this.deliveryDetails = deliveryDetails;
    }

    /** The buyer's note for the delivery. */
    public String getDeliveryInstructions() {
        return deliveryInstructions;
    }

    /** Sets the delivery note. */
    public void setDeliveryInstructions(String deliveryInstructions) {
        this.deliveryInstructions = deliveryInstructions;
    }

    /** The order lines. */
    public List<AdminOrderItemRow> getItems() {
        return items;
    }

    /** Sets the order lines. */
    public void setItems(List<AdminOrderItemRow> items) {
        this.items = items;
    }
}
