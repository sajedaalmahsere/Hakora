package com.axsos.hakora.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Edit profile form (buyer-profile.jsp). The email cannot be changed here. */
public class ProfileForm {

    /*
     * One message for "empty" and "too short": the name is trimmed, so an empty field is ""
     * and fails @Size(min = 3). @NotNull only catches a missing field, so the buyer never
     * sees two messages at once. The page's maxlength="100" keeps it under the max.
     */
    @NotNull(message = "اكتب اسمك الكامل (3 أحرف على الأقل).")
    @Size(min = 3, max = 100, message = "اكتب اسمك الكامل (3 أحرف على الأقل).")
    private String fullName;

    /** Empty → this message; otherwise the format is checked by UserService.isValidPhone(). */
    @NotBlank(message = "أدخل رقم الهاتف.")
    private String phone;

    public ProfileForm() {
    }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName == null ? null : fullName.trim(); }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone == null ? null : phone.trim(); }
}
