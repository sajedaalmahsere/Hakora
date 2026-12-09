package com.axsos.hakora.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

/** Data sent by the login form (WEB-INF/login.jsp). Messages are i18n keys from /js/i18n.js. */
public class LoginForm {

    @NotBlank(message = "err.emailRequired")
    @Email(regexp = RegisterForm.EMAIL_REGEX, message = "err.emailInvalid")
    private String email;

    @NotBlank(message = "err.passwordRequired")
    private String password;

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email == null ? null : email.trim(); }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
}
