package com.axsos.hakora.dto;

import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/**
 * Data sent by the register form (WEB-INF/register.jsp).
 * Messages are i18n keys from /js/i18n.js, so the JSP can show them in Arabic or English.
 * Cross-field checks (password match, seller type, phone digits, unique email) live in UserService.
 */
public class RegisterForm {

    public static final String EMAIL_REGEX = "^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$";

    @NotBlank(message = "err.roleRequired")
    @Pattern(regexp = "BUYER|SELLER", message = "err.roleRequired")
    private String role;

    /** FARMER | HOME_PRODUCER – only sent when role = SELLER. */
    private String sellerType;

    @NotBlank(message = "err.nameRequired")
    @Size(min = 3, max = 100, message = "err.nameRequired")
    private String fullName;

    @NotBlank(message = "err.emailRequired")
    @Email(regexp = EMAIL_REGEX, message = "err.emailInvalid")
    @Size(max = 255, message = "err.emailInvalid")
    private String email;

    @NotBlank(message = "err.phoneRequired")
    private String phone;

    @NotBlank(message = "err.passwordRequired")
    @Size(min = 8, message = "err.passwordShort")
    @Size(max = 72, message = "err.passwordLong") // BCrypt only uses the first 72 bytes
    private String password;

    @NotBlank(message = "err.confirmRequired")
    private String confirmPassword;

    /** Checkbox: "on" -> true, missing -> false. */
    @AssertTrue(message = "err.termsRequired")
    private boolean terms;

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public String getSellerType() { return sellerType; }
    public void setSellerType(String sellerType) { this.sellerType = sellerType; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName == null ? null : fullName.trim(); }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email == null ? null : email.trim(); }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone == null ? null : phone.trim(); }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getConfirmPassword() { return confirmPassword; }
    public void setConfirmPassword(String confirmPassword) { this.confirmPassword = confirmPassword; }

    public boolean isTerms() { return terms; }
    public void setTerms(boolean terms) { this.terms = terms; }

    public boolean isSeller() { return "SELLER".equals(role); }
}
