package com.axsos.hakora.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Add / edit address form (buyer-address-form.jsp). */
public class AddressForm {

    @NotBlank(message = "اختر المدينة.")
    private String city;

    @NotBlank(message = "اكتب اسم الشارع.")
    @Size(max = 255, message = "اسم الشارع طويل جداً.")
    private String street;

    @NotBlank(message = "اكتب تفاصيل العنوان.")
    @Size(min = 10, max = 255, message = "اكتب 10 أحرف على الأقل: الحي، رقم العمارة، الطابق أو معلماً قريباً.")
    private String details;

    public AddressForm() {
    }

    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }

    public String getStreet() { return street; }
    public void setStreet(String street) { this.street = street == null ? null : street.trim(); }

    public String getDetails() { return details; }
    public void setDetails(String details) { this.details = details == null ? null : details.trim(); }
}
