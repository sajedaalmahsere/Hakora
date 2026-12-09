package com.axsos.hakora.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Edit profile form (buyer-profile.jsp). The email cannot be changed here. */
public class ProfileForm {

    @NotBlank(message = "اكتب اسمك الكامل.")
    @Size(min = 3, max = 100, message = "الاسم يجب أن يكون بين 3 و100 حرف.")
    private String fullName;

    @NotBlank(message = "أدخل رقم الهاتف.")
    private String phone;

    public ProfileForm() {
    }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName == null ? null : fullName.trim(); }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone == null ? null : phone.trim(); }
}
