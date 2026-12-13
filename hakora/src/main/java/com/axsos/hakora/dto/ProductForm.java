package com.axsos.hakora.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.multipart.MultipartFile;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PastOrPresent;
import jakarta.validation.constraints.Size;

/** Add / edit product form (seller-product-form.jsp). */
public class ProductForm {

    @NotBlank(message = "اكتب اسم المنتج.")
    @Size(min = 2, max = 100, message = "اسم المنتج يجب أن يكون بين 2 و100 حرف.")
    private String name;

    @NotBlank(message = "اكتب وصف المنتج.")
    @Size(min = 10, max = 1000, message = "الوصف يجب أن يكون بين 10 و1000 حرف.")
    private String description;

    @NotNull(message = "اختر فئة المنتج.")
    private Long categoryId;

    @NotBlank(message = "اختر وحدة البيع.")
    private String unit;

    @NotNull(message = "أدخل السعر.")
    @DecimalMin(value = "0.01", message = "أدخل سعراً أكبر من صفر.")
    @DecimalMax(value = "10000", message = "السعر كبير جداً، تأكد منه.")
    private BigDecimal price;

    @NotNull(message = "أدخل الكمية المتوفرة.")
    @Min(value = 0, message = "الكمية لا يمكن أن تكون أقل من صفر.")
    @Max(value = 100000, message = "الكمية كبيرة جداً، تأكد منها.")
    private Integer quantity;

    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    @PastOrPresent(message = "لا يمكن أن يكون التاريخ في المستقبل.")
    private LocalDate productionDate;

    /**
     * The image the seller chose (input type="file" name="imageFile"). Empty when no new file was chosen.
     * It is checked and saved by ImageStorageService; only its web address ends up in Product.imageUrl.
     * (There is no imageUrl field here on purpose: the browser must not be able to choose the image address.)
     */
    private MultipartFile imageFile;

    /** Edit page: true when the seller clicked "remove image". */
    private boolean removeImage;

    private boolean availability = true;

    public ProductForm() {
    }

    public String getName() { return name; }
    public void setName(String name) { this.name = name == null ? null : name.trim(); }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description == null ? null : description.trim(); }

    public Long getCategoryId() { return categoryId; }
    public void setCategoryId(Long categoryId) { this.categoryId = categoryId; }

    public String getUnit() { return unit; }
    public void setUnit(String unit) { this.unit = unit; }

    public BigDecimal getPrice() { return price; }
    public void setPrice(BigDecimal price) { this.price = price; }

    public Integer getQuantity() { return quantity; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }

    public LocalDate getProductionDate() { return productionDate; }
    public void setProductionDate(LocalDate productionDate) { this.productionDate = productionDate; }

    public MultipartFile getImageFile() { return imageFile; }
    public void setImageFile(MultipartFile imageFile) { this.imageFile = imageFile; }

    public boolean isRemoveImage() { return removeImage; }
    public void setRemoveImage(boolean removeImage) { this.removeImage = removeImage; }

    // ---- Health certificate of the store (home producers only): a new file + its expiry date ----
    // A home producer can't publish or edit products without a valid certificate (SellerController.checkCertificate).
    private MultipartFile certificateFile;

    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    private LocalDate certificateExpiry;

    public MultipartFile getCertificateFile() { return certificateFile; }
    public void setCertificateFile(MultipartFile certificateFile) { this.certificateFile = certificateFile; }

    public LocalDate getCertificateExpiry() { return certificateExpiry; }
    public void setCertificateExpiry(LocalDate certificateExpiry) { this.certificateExpiry = certificateExpiry; }

    public boolean isAvailability() { return availability; }
    public void setAvailability(boolean availability) { this.availability = availability; }
}