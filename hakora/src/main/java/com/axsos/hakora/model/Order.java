package com.axsos.hakora.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

import jakarta.persistence.*;

@Entity
@Table(name = "orders")
public class Order {

    public static final String DELIVERY = "DELIVERY";
    public static final String PICKUP = "PICKUP";
    public static final String CASH_ON_DELIVERY = "CASH_ON_DELIVERY";
    public static final String CASH_ON_PICKUP = "CASH_ON_PICKUP";

    private static final DateTimeFormatter DATE_TEXT = DateTimeFormatter.ofPattern("d MMMM yyyy", Locale.forLanguageTag("ar"));

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private BigDecimal totalPrice;

    /** DELIVERY | PICKUP */
    private String fulfillmentMethod;

    /** One of the OrderStatus names, e.g. "PENDING". */
    private String orderStatus;

    /** CASH_ON_DELIVERY | CASH_ON_PICKUP – never marked as paid. */
    private String paymentMethod;

    @Column(updatable = false)
    private LocalDateTime createdAt;

    // ----- Delivery snapshot: copied from the address and the buyer at order time,
    //       so editing or deleting the address later never changes this order. -----
    private String deliveryCity;

    private String deliveryStreet;

    private String deliveryDetails;

    @Column(columnDefinition = "TEXT")
    private String deliveryInstructions;

    private String recipientName;

    private String recipientPhone;

    @ManyToOne
    @JoinColumn(name = "customer_id", nullable = false)
    private User customer;

    /** The address chosen at checkout (null for pickup, or after the buyer deletes it). */
    @ManyToOne
    @JoinColumn(name = "address_id")
    private Address address;

    @OneToMany(mappedBy = "order", cascade = CascadeType.ALL,
            orphanRemoval = true)
    private List<OrderItem> orderItems = new ArrayList<>();

    // Constructors
    public Order() {
    }

    @PrePersist
    protected void onCreate() {
        this.createdAt = LocalDateTime.now();
    }

    // ===== Helpers for the JSP pages (not saved in the database) =====

    public boolean isPickup() {
        return PICKUP.equals(fulfillmentMethod);
    }

    public OrderStatus getStatus() {
        return OrderStatus.valueOf(orderStatus);
    }

    public String getStatusLabel() {
        return getStatus().label(isPickup());
    }

    /** active | done | cancelled */
    public String getStatusGroup() {
        return getStatus().group();
    }

       /** The buyer can cancel until the seller marks the order ready. */
    public boolean isCancellableByBuyer() {
        return false;
    }

    public String getFulfillmentLabel() {
        return isPickup() ? "استلام من البائع" : "توصيل";
    }

    public String getPaymentLabel() {
        if (CASH_ON_PICKUP.equals(paymentMethod)) {
            return "الدفع نقداً عند الاستلام";
        }
        return "الدفع نقداً عند التوصيل";
    }

    public String getCreatedAtText() {
        if (createdAt == null) {
            return "";
        }
        return createdAt.format(DATE_TEXT);
    }

    /** Every order belongs to one seller: the seller of its products. */
    public SellerProfile getSeller() {
        if (orderItems.isEmpty()) {
            return null;
        }
        return orderItems.get(0).getProduct().getSeller();
    }

    // Getters and Setters

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public BigDecimal getTotalPrice() {
        return totalPrice;
    }

    public void setTotalPrice(BigDecimal totalPrice) {
        this.totalPrice = totalPrice;
    }

    public String getFulfillmentMethod() {
        return fulfillmentMethod;
    }

    public void setFulfillmentMethod(String fulfillmentMethod) {
        this.fulfillmentMethod = fulfillmentMethod;
    }

    public String getOrderStatus() {
        return orderStatus;
    }

    public void setOrderStatus(String orderStatus) {
        this.orderStatus = orderStatus;
    }

    public String getPaymentMethod() {
        return paymentMethod;
    }

    public void setPaymentMethod(String paymentMethod) {
        this.paymentMethod = paymentMethod;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public String getDeliveryCity() {
        return deliveryCity;
    }

    public void setDeliveryCity(String deliveryCity) {
        this.deliveryCity = deliveryCity;
    }

    public String getDeliveryStreet() {
        return deliveryStreet;
    }

    public void setDeliveryStreet(String deliveryStreet) {
        this.deliveryStreet = deliveryStreet;
    }

    public String getDeliveryDetails() {
        return deliveryDetails;
    }

    public void setDeliveryDetails(String deliveryDetails) {
        this.deliveryDetails = deliveryDetails;
    }

    public String getDeliveryInstructions() {
        return deliveryInstructions;
    }

    public void setDeliveryInstructions(String deliveryInstructions) {
        this.deliveryInstructions = deliveryInstructions;
    }

    public String getRecipientName() {
        return recipientName;
    }

    public void setRecipientName(String recipientName) {
        this.recipientName = recipientName;
    }

    public String getRecipientPhone() {
        return recipientPhone;
    }

    public void setRecipientPhone(String recipientPhone) {
        this.recipientPhone = recipientPhone;
    }

    public User getCustomer() {
        return customer;
    }

    public void setCustomer(User customer) {
        this.customer = customer;
    }

    public Address getAddress() {
        return address;
    }

    public void setAddress(Address address) {
        this.address = address;
    }

    public List<OrderItem> getOrderItems() {
        return orderItems;
    }

    public void setOrderItems(List<OrderItem> orderItems) {
        this.orderItems = orderItems;
    }
}
