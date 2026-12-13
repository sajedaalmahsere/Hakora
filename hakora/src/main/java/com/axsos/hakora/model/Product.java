
package com.axsos.hakora.model;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.Duration;
import java.time.LocalDateTime;
import jakarta.persistence.*;

@Entity
@Table(name = "products")
public class Product {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(nullable = false)
    private BigDecimal price;

    private String unit;

    private Integer quantity;

    private String imageUrl;

    /** An expired product that is part of an order: hidden everywhere, kept only so the old orders still work. */
    private boolean archived;
 /** How long a product stays in the store after it was published (or renewed). */
    public static final long LIFETIME_HOURS = 24;

    /** When it was published (or renewed). null for products added before this feature. */
    private LocalDateTime publishedAt;
    private LocalDate productionDate;

    private boolean availability = true;

    @ManyToOne
    @JoinColumn(name = "seller_id", nullable = false)
    private SellerProfile seller;

    @ManyToOne
    @JoinColumn(name = "category_id", nullable = false)
    private Category category;

    // Constructors
    public Product() {
    }

    public Product(String name, String description, BigDecimal price,
                   String unit, Integer quantity, String imageUrl,
                   LocalDate productionDate, boolean availability) {
        this.name = name;
        this.description = description;
        this.price = price;
        this.unit = unit;
        this.quantity = quantity;
        this.imageUrl = imageUrl;
        this.productionDate = productionDate;
        this.availability = availability;
    }

    // Getters and Setters

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public String getUnit() {
        return unit;
    }

    public void setUnit(String unit) {
        this.unit = unit;
    }

    public Integer getQuantity() {
        return quantity;
    }

    public void setQuantity(Integer quantity) {
        this.quantity = quantity;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public LocalDate getProductionDate() {
        return productionDate;
    }

    public void setProductionDate(LocalDate productionDate) {
        this.productionDate = productionDate;
    }

    public boolean isAvailability() {
        return availability;
    }

    public void setAvailability(boolean availability) {
        this.availability = availability;
    }

    public SellerProfile getSeller() {
        return seller;
    }

    public void setSeller(SellerProfile seller) {
        this.seller = seller;
    }

    public Category getCategory() {
        return category;
    }

    public void setCategory(Category category) {
        this.category = category;
    }
     public boolean isArchived() {
        return archived;
    }

    public void setArchived(boolean archived) {
        this.archived = archived;
    }

    public String getStockStatus() {
        if (!availability) {
            return "hidden";
        }
        if (quantity != null && quantity <= 0) {
            return "out";
        }
        if (quantity != null && quantity <= 5) {
            return "low";
        }
        return "ok";
    }
     public LocalDateTime getPublishedAt() {
        return publishedAt;
    }

    public void setPublishedAt(LocalDateTime publishedAt) {
        this.publishedAt = publishedAt;
    }

    /** True when the 24 hours are over: the store doesn't show it, and the cleanup job will remove it. */
    public boolean isExpired() {
        return publishedAt != null && LocalDateTime.now().isAfter(publishedAt.plusHours(LIFETIME_HOURS));
    }

    /** Whole hours left before it is deleted (rounded up); 0 when over; null for old products without a date. */
    public Long getHoursLeft() {
        if (publishedAt == null) {
            return null;
        }
        long minutes = Duration.between(LocalDateTime.now(), publishedAt.plusHours(LIFETIME_HOURS)).toMinutes();
        return minutes <= 0 ? 0L : (minutes + 59) / 60;
    }
}
