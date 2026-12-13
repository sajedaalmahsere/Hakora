package com.axsos.hakora.dto;

import java.time.LocalDate;

import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.multipart.MultipartFile;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Store profile form (seller-store.jsp). Saved into the seller's SellerProfile. */
public class StoreForm {

    @NotBlank(message = "اكتب اسم المتجر.")
    @Size(min = 3, max = 100, message = "اسم المتجر يجب أن يكون بين 3 و100 حرف.")
    private String businessName;

    @NotBlank(message = "اختر نوع البائع.")
    private String sellerType;

    @NotBlank(message = "اختر المدينة.")
    private String city;

    @Size(max = 255, message = "العنوان طويل جداً.")
    private String address;

    @Size(max = 1000, message = "الوصف طويل جداً (الحد الأقصى 1000 حرف).")
    private String description;

    private boolean offersDelivery;

    private boolean offersPickup;

    // ---- Health certificate (home producers only, optional). Checked in SellerController + CertificateService. ----

    /** The new certificate file, or empty when the seller did not choose one. */
    private MultipartFile certificateFile;

    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    private LocalDate certificateExpiry;

    /** true when the seller pressed «إزالة الملف» on the saved certificate. */
    private boolean removeCertificate;

    public StoreForm() {
    }

    public String getBusinessName() { return businessName; }
    public void setBusinessName(String businessName) { this.businessName = businessName == null ? null : businessName.trim(); }

    public String getSellerType() { return sellerType; }
    public void setSellerType(String sellerType) { this.sellerType = sellerType; }

    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address == null ? null : address.trim(); }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description == null ? null : description.trim(); }

    public boolean isOffersDelivery() { return offersDelivery; }
    public void setOffersDelivery(boolean offersDelivery) { this.offersDelivery = offersDelivery; }

    public boolean isOffersPickup() { return offersPickup; }
    public void setOffersPickup(boolean offersPickup) { this.offersPickup = offersPickup; }

    public MultipartFile getCertificateFile() { return certificateFile; }
    public void setCertificateFile(MultipartFile certificateFile) { this.certificateFile = certificateFile; }

    public LocalDate getCertificateExpiry() { return certificateExpiry; }
    public void setCertificateExpiry(LocalDate certificateExpiry) { this.certificateExpiry = certificateExpiry; }

    public boolean isRemoveCertificate() { return removeCertificate; }
    public void setRemoveCertificate(boolean removeCertificate) { this.removeCertificate = removeCertificate; }
}