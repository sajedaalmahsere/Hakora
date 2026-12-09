
package com.axsos.hakora.model;

import jakarta.persistence.*;

@Entity
@Table(name = "seller_profiles")
public class SellerProfile {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String sellerType;

    private String businessName;

    @Column(columnDefinition = "TEXT")
    private String description;

    private boolean offersDelivery;

    private boolean offersPickup;

    // Where the seller is (shown on product cards, used by the city filter, and as the pickup place).
    private String city;

    private String address;

    @OneToOne
    @JoinColumn(name = "user_id", nullable = false, unique = true)
    private User user;

    // Constructors
    public SellerProfile() {
    }

    public SellerProfile(String sellerType, String businessName,
                        String description, boolean offersDelivery,
                        boolean offersPickup) {
        this.sellerType = sellerType;
        this.businessName = businessName;
        this.description = description;
        this.offersDelivery = offersDelivery;
        this.offersPickup = offersPickup;
    }

    // Getters and Setters

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getSellerType() {
        return sellerType;
    }

    public void setSellerType(String sellerType) {
        this.sellerType = sellerType;
    }

    public String getBusinessName() {
        return businessName;
    }

    public void setBusinessName(String businessName) {
        this.businessName = businessName;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public boolean isOffersDelivery() {
        return offersDelivery;
    }

    public void setOffersDelivery(boolean offersDelivery) {
        this.offersDelivery = offersDelivery;
    }

    public boolean isOffersPickup() {
        return offersPickup;
    }

    public void setOffersPickup(boolean offersPickup) {
        this.offersPickup = offersPickup;
    }

    public String getCity() {
        return city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public User getUser() {
        return user;
    }

    public void setUser(User user) {
        this.user = user;
    }
}
