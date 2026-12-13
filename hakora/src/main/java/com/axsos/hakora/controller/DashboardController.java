package com.axsos.hakora.controller;

import java.security.Principal;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

import com.axsos.hakora.model.User;
import com.axsos.hakora.service.UserService;

/**
 * The navbar's «لوحة التحكم» link (/dashboard) sends each user to their own dashboard.
 * Only signed-in users get here (SecurityConfig), so principal is never null.
 */
@Controller
public class DashboardController {

    private final UserService userService;

    public DashboardController(UserService userService) {
        this.userService = userService;
    }

    @GetMapping("/dashboard")
    public String dashboard(Principal principal) {
        User user = userService.findByEmail(principal.getName());
        if (user == null) {
            return "redirect:/"; // the account no longer exists
        }
        if (UserService.ROLE_BUYER.equals(user.getRole())) {
            return "redirect:/buyer/dashboard";
        }
        if (UserService.ROLE_SELLER.equals(user.getRole())) {
            return "redirect:/seller/dashboard";
        }
        if (UserService.ROLE_ADMIN.equals(user.getRole())) {
            return "redirect:/admin";
        }
        return "redirect:/";
    }
}
