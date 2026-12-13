package com.axsos.hakora.dto;

import java.math.BigDecimal;

/**
 * The numbers of the admin overview page. All of them are calculated in AdminService.
 */
public class AdminStats {

    // users
    private long users;
    private long buyers;
    private long sellers;
    // stores
    private long stores;
    private long farmers;
    private long homeProducers;
    // products
    private long productsOnShow;
    private long productsAvailable;
    private long productsNotAvailable;
    private long productsOld;          // on show, old product without a 24-hour lifetime
    private long productsEndingSoon;   // on show, 1–6 hours left
    private long productsWaiting;      // expired, not archived yet (waiting for the cleanup job)
    private long productsArchived;
    // orders
    private long orders;
    private long activeOrders;
    private long completedOrders;
    private long cancelledOrders;
    private long weekOrders;           // last 7 days
    private BigDecimal sales = BigDecimal.ZERO;
    private BigDecimal average = BigDecimal.ZERO;
    // delivery vs pickup (all orders, cancelled ones too)
    private long deliveryOrders;
    private long pickupOrders;
    private int deliveryPercent;
    private int pickupPercent;
    private long storesDelivering;
    private long storesPickup;

    /** All buyer and seller accounts (no admins). */
    public long getUsers() {
        return users;
    }

    /** Sets the users count. */
    public void setUsers(long users) {
        this.users = users;
    }

    /** Buyer accounts. */
    public long getBuyers() {
        return buyers;
    }

    /** Sets the buyers count. */
    public void setBuyers(long buyers) {
        this.buyers = buyers;
    }

    /** Seller accounts. */
    public long getSellers() {
        return sellers;
    }

    /** Sets the sellers count. */
    public void setSellers(long sellers) {
        this.sellers = sellers;
    }

    /** Stores (SellerProfile rows). */
    public long getStores() {
        return stores;
    }

    /** Sets the stores count. */
    public void setStores(long stores) {
        this.stores = stores;
    }

    /** Farmer stores. */
    public long getFarmers() {
        return farmers;
    }

    /** Sets the farmers count. */
    public void setFarmers(long farmers) {
        this.farmers = farmers;
    }

    /** Home producer stores. */
    public long getHomeProducers() {
        return homeProducers;
    }

    /** Sets the home producers count. */
    public void setHomeProducers(long homeProducers) {
        this.homeProducers = homeProducers;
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

    /** Old products on show without a lifetime. */
    public long getProductsOld() {
        return productsOld;
    }

    /** Sets old products. */
    public void setProductsOld(long productsOld) {
        this.productsOld = productsOld;
    }

    /** Products ending within 6 hours. */
    public long getProductsEndingSoon() {
        return productsEndingSoon;
    }

    /** Sets products ending soon. */
    public void setProductsEndingSoon(long productsEndingSoon) {
        this.productsEndingSoon = productsEndingSoon;
    }

    /** Expired products waiting for the cleanup job. */
    public long getProductsWaiting() {
        return productsWaiting;
    }

    /** Sets products waiting. */
    public void setProductsWaiting(long productsWaiting) {
        this.productsWaiting = productsWaiting;
    }

    /** Archived products. */
    public long getProductsArchived() {
        return productsArchived;
    }

    /** Sets archived products. */
    public void setProductsArchived(long productsArchived) {
        this.productsArchived = productsArchived;
    }

    /** All orders. */
    public long getOrders() {
        return orders;
    }

    /** Sets all orders. */
    public void setOrders(long orders) {
        this.orders = orders;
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

    /** Cancelled orders. */
    public long getCancelledOrders() {
        return cancelledOrders;
    }

    /** Sets cancelled orders. */
    public void setCancelledOrders(long cancelledOrders) {
        this.cancelledOrders = cancelledOrders;
    }

    /** Orders of the last 7 days. */
    public long getWeekOrders() {
        return weekOrders;
    }

    /** Sets the orders of the last 7 days. */
    public void setWeekOrders(long weekOrders) {
        this.weekOrders = weekOrders;
    }

    /** Sales of completed orders. */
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

    /** Delivery orders. */
    public long getDeliveryOrders() {
        return deliveryOrders;
    }

    /** Sets delivery orders. */
    public void setDeliveryOrders(long deliveryOrders) {
        this.deliveryOrders = deliveryOrders;
    }

    /** Pickup orders. */
    public long getPickupOrders() {
        return pickupOrders;
    }

    /** Sets pickup orders. */
    public void setPickupOrders(long pickupOrders) {
        this.pickupOrders = pickupOrders;
    }

    /** Delivery share in percent. */
    public int getDeliveryPercent() {
        return deliveryPercent;
    }

    /** Sets the delivery share. */
    public void setDeliveryPercent(int deliveryPercent) {
        this.deliveryPercent = deliveryPercent;
    }

    /** Pickup share in percent. */
    public int getPickupPercent() {
        return pickupPercent;
    }

    /** Sets the pickup share. */
    public void setPickupPercent(int pickupPercent) {
        this.pickupPercent = pickupPercent;
    }

    /** Stores that deliver. */
    public long getStoresDelivering() {
        return storesDelivering;
    }

    /** Sets stores that deliver. */
    public void setStoresDelivering(long storesDelivering) {
        this.storesDelivering = storesDelivering;
    }

    /** Stores that allow pickup. */
    public long getStoresPickup() {
        return storesPickup;
    }

    /** Sets stores that allow pickup. */
    public void setStoresPickup(long storesPickup) {
        this.storesPickup = storesPickup;
    }
}
