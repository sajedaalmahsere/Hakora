package com.axsos.hakora.controller;

import java.security.Principal;
import java.util.HashMap;
import java.util.Map;

import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.logout.SecurityContextLogoutHandler;
import org.springframework.web.bind.annotation.RequestParam;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import com.axsos.hakora.dto.RegisterForm;
import com.axsos.hakora.service.EmailTakenException;
import com.axsos.hakora.service.UserService;

import jakarta.validation.Valid;

/**
 * The login and register pages.
 * POST /login and POST /logout are handled by Spring Security (see config/SecurityConfig).
 */
@Controller
public class AuthController {

    private final UserService userService;

    public AuthController(UserService userService) {
        this.userService = userService;
    }

    // ================= REGISTER =================

        @GetMapping("/register")
    public String registerPage(@RequestParam(value = "role", required = false) String role,
                               Principal principal, HttpServletRequest request, Model model) {

        boolean wantsSeller = "seller".equalsIgnoreCase(role);   // /register?role=seller

        if (principal != null) {   // already signed in
            if (!wantsSeller) {
                return "redirect:/";
            }
            if (request.isUserInRole("SELLER")) {
                return "redirect:/seller/dashboard";   // already a seller
            }
            // A buyer who wants a seller account: show the form (a new email).
            model.addAttribute("switchFromBuyer", true);
        }

        if (wantsSeller) {
            model.addAttribute("role", "SELLER");   // register.jsp selects «بائع» and shows the seller type
        }
        return "register.jsp";
    }

        @PostMapping("/register")
    public String register(
            @Valid @ModelAttribute("registerForm") RegisterForm form,
            BindingResult result,
            Model model,
            Principal principal, HttpServletRequest request, HttpServletResponse response) {

        // Checks the annotations can't do: password match, seller type, phone digits, unique email.
        userService.validateRegistration(form, result);

        if (result.hasErrors()) {
            showRegisterErrors(form, result, model);
            return "register.jsp";
        }

        try {
            userService.register(form);

            // A buyer who opened this page to create a seller account is signed out now,
            // so the new user signs in with the new email on the login page.
            if (principal != null) {
                new SecurityContextLogoutHandler().logout(request, response,
                        SecurityContextHolder.getContext().getAuthentication());
            }
            return "redirect:/login?registered";

        } catch (EmailTakenException e) {

            result.rejectValue("email", "taken", "err.emailTaken");
            showRegisterErrors(form, result, model);
            return "register.jsp";

        } catch (DataAccessException e) {

            refillRegisterForm(form, model);
            model.addAttribute("registerError", "err.server");
            return "register.jsp";
        }
    }

    /**
     * register.jsp shows field errors from a map "field name -> i18n key" (fieldErrors).
     * Role, seller type and terms have no error box filled by the server, so their message goes above the form.
     */
    private void showRegisterErrors(RegisterForm form, BindingResult result, Model model) {
        Map<String, String> fieldErrors = new HashMap<>();
        String registerError = null;

        for (FieldError error : result.getFieldErrors()) {
            String field = error.getField();
            String key = error.getDefaultMessage();

            if (field.equals("role") || field.equals("sellerType") || field.equals("terms")) {
                if (registerError == null) {
                    registerError = key;
                }
            } else if (!fieldErrors.containsKey(field)) {
                fieldErrors.put(field, key); // only the first error of each field
            }
        }

        model.addAttribute("fieldErrors", fieldErrors);
        model.addAttribute("registerError", registerError);
        refillRegisterForm(form, model);
    }

    /** Puts the typed values back into the form (never the passwords). */
    private void refillRegisterForm(RegisterForm form, Model model) {
        model.addAttribute("fullName", form.getFullName());
        model.addAttribute("email", form.getEmail());
        model.addAttribute("phone", form.getPhone());
        model.addAttribute("role", form.getRole());
        model.addAttribute("sellerType", form.getSellerType());
    }

    // ================= LOGIN =================

    /**
     * Shows the login form. The form posts to /login, where Spring Security checks the email and password.
     * Spring then comes back here with ?error (wrong email or password), and after logout with ?logout.
     * Registration sends the user here with ?registered.
     */
    @GetMapping("/login")
    public String loginPage(Principal principal) {

        if (principal != null) {
            return "redirect:/"; // already signed in
        }

        return "login.jsp";
    }
}
