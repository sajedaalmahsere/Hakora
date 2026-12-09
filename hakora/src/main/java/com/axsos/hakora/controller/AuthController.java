
package com.axsos.hakora.controller;

import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;

import com.axsos.hakora.config.AuthSession;
import com.axsos.hakora.dto.LoginForm;
import com.axsos.hakora.dto.RegisterForm;
import com.axsos.hakora.model.User;
import com.axsos.hakora.service.EmailTakenException;
import com.axsos.hakora.service.UserService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;

@Controller
public class AuthController {

    private final UserService userService;

    public AuthController(UserService userService) {
        this.userService = userService;
    }

    // ================= REGISTER =================

    @GetMapping("/register")
    public String registerPage(HttpSession session) {

        if (AuthSession.isSignedIn(session)) {
            return "redirect:/";
        }

        return "register.jsp";
    }

    @PostMapping("/register")
    public String register(
            @Valid @ModelAttribute("registerForm") RegisterForm form,
            BindingResult result,
            Model model,
            HttpServletRequest request) {

        if (result.hasErrors()) {
            model.addAttribute("registerError", "Please check your information.");
            return "register.jsp";
        }

        try {
            User user = userService.register(form);

            // Automatically log in after registration
            AuthSession.signIn(request, user);

            return "redirect:/";

        } catch (EmailTakenException e) {

            model.addAttribute("registerError", "This email is already registered.");
            return "register.jsp";

        } catch (DataAccessException e) {

            model.addAttribute("registerError", "Something went wrong. Please try again.");
            return "register.jsp";
        }
    }

    // ================= LOGIN =================

    @GetMapping("/login")
    public String loginPage(HttpSession session) {

        if (AuthSession.isSignedIn(session)) {
            return "redirect:/";
        }

        return "login.jsp";
    }

    @PostMapping("/login")
    public String login(
            @Valid @ModelAttribute("loginForm") LoginForm form,
            BindingResult result,
            Model model,
            HttpServletRequest request) {

        if (result.hasErrors()) {
            model.addAttribute("loginError", "Please enter valid information.");
            model.addAttribute("email", form.getEmail());

            return "login.jsp";
        }

        try {
            User user = userService.authenticate(
                    form.getEmail(),
                    form.getPassword()
            ).orElse(null);

            if (user == null) {
                model.addAttribute("loginError", "Invalid email or password.");
                model.addAttribute("email", form.getEmail());

                return "login.jsp";
            }

            String redirectUrl = AuthSession.signIn(request, user);

            return "redirect:" + redirectUrl;

        } catch (DataAccessException e) {

            model.addAttribute("loginError", "Something went wrong. Please try again.");
            return "login.jsp";
        }
    }

    // ================= LOGOUT =================

    @RequestMapping(value = "/logout", method = {
            RequestMethod.GET,
            RequestMethod.POST
    })
    public String logout(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        if (session != null) {
            session.invalidate();
        }

        return "redirect:/";
    }
}
