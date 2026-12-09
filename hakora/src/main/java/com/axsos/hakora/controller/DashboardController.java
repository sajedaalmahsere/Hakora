package com.axsos.hakora.controller;

import java.util.Optional;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

import com.axsos.hakora.model.User;
import com.axsos.hakora.service.UserService;

import jakarta.servlet.http.HttpSession;

/** The navbar's «لوحة التحكم» link (/dashboard) sends each user to their own dashboard. */
@Controller
public class DashboardController {

    private final UserService userService;

    public DashboardController(UserService userService) {
        this.userService = userService;
    }

    @GetMapping("/dashboard")
    public String dashboard(HttpSession session) {
        Long userId = (Long) session.getAttribute("userId");
        if (userId == null) {
            return "redirect:/login";
        }
        Optional<User> user = userService.findById(userId);
        if (!user.isPresent()) {
            session.invalidate(); // the account no longer exists
            return "redirect:/login";
        }
        if (UserService.ROLE_BUYER.equals(user.get().getRole())) {
            return "redirect:/buyer/dashboard";
        }
                if (UserService.ROLE_SELLER.equals(user.get().getRole())) {
            return "redirect:/seller/dashboard";
        }
        return "redirect:/";
    }
}
