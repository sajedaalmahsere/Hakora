package com.axsos.hakora.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Add / edit address form (buyer-address-form.jsp). */
public class AddressForm {

    /** Must also be one of AddressService.CITIES (checked in the controller). */
    @NotBlank(message = "اختر المدينة.")
    private String city;

    @NotBlank(message = "اكتب اسم الشارع.")
    @Size(max = 255, message = "اسم الشارع طويل جداً.")
    private String street;

    /*
     * One message for "empty" and "too short": the text is trimmed, so an empty field is ""
     * and fails @Size(min = 10). @NotNull only catches a missing field, so the buyer never
     * sees the same message twice. The page's maxlength="255" keeps it under the max.
     */
    @NotNull(message = "أضف الحي ورقم البناية على الأقل (10 أحرف أو أكثر).")
    @Size(min = 10, max = 255, message = "أضف الحي ورقم البناية على الأقل (10 أحرف أو أكثر).")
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
