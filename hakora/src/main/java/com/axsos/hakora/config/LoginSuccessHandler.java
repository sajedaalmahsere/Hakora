package com.axsos.hakora.config;

import java.io.IOException;
import java.util.Locale;
import java.util.Optional;

import org.springframework.security.core.Authentication;
import org.springframework.security.web.authentication.SavedRequestAwareAuthenticationSuccessHandler;
import org.springframework.stereotype.Component;

import com.axsos.hakora.model.User;
import com.axsos.hakora.repository.UserRepository;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Runs after a successful login.
 * 1. Saves the user's name and role in the session, ONLY so the header can show them
 *    (site-header.jsp reads sessionScope.userName / userRole). Security never uses these values.
 * 2. Sends the user back to the page that needed a login (Spring remembers it), otherwise to "/".
 */
@Component
public class LoginSuccessHandler extends SavedRequestAwareAuthenticationSuccessHandler {

    private final UserRepository userRepository;

    public LoginSuccessHandler(UserRepository userRepository) {
        this.userRepository = userRepository;
        setDefaultTargetUrl("/");
    }

    @Override
    public void onAuthenticationSuccess(HttpServletRequest request, HttpServletResponse response,
            Authentication authentication) throws ServletException, IOException {

        String email = authentication.getName().trim().toLowerCase(Locale.ROOT);
        Optional<User> user = userRepository.findByEmailIgnoreCase(email);
        if (user.isPresent()) {
            HttpSession session = request.getSession();
            session.setAttribute("userName", user.get().getFullName());
            session.setAttribute("userRole", user.get().getRole());
        }

        super.onAuthenticationSuccess(request, response, authentication);
    }
}
