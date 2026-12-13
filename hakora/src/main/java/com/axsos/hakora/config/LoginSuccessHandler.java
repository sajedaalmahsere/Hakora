package com.axsos.hakora.config;

import java.io.IOException;
import java.util.Locale;
import java.util.Optional;
import org.springframework.security.core.GrantedAuthority;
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
 * 1. Saves the user's name in the session, ONLY so the header can show it
 *    (site-header.jsp reads sessionScope.userName). Security never uses this value;
 *    the role comes from Spring Security (isUserInRole).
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
        }

        // The admin always starts on the admin dashboard (the shop pages are not for this account).
        if (isAdmin(authentication)) {
            clearAuthenticationAttributes(request);
            getRedirectStrategy().sendRedirect(request, response, "/admin");
            return;
        }

        super.onAuthenticationSuccess(request, response, authentication);
    }

        /**
     * Used when there is no saved page to go back to: a seller lands on the seller dashboard,
     * everyone else on "/". (If the user was sent to the login page from another page, Spring still returns there.)
     */
    @Override
    protected String determineTargetUrl(HttpServletRequest request, HttpServletResponse response,
            Authentication authentication) {
        for (GrantedAuthority authority : authentication.getAuthorities()) {
            if ("ROLE_SELLER".equals(authority.getAuthority())) {
                return "/seller/dashboard";
            }
        }
        return super.determineTargetUrl(request, response, authentication);
    }

    /** True when the signed-in user has the ADMIN role (Spring calls it ROLE_ADMIN). */
    private boolean isAdmin(Authentication authentication) {
        for (GrantedAuthority authority : authentication.getAuthorities()) {
            if ("ROLE_ADMIN".equals(authority.getAuthority())) {
                return true;
            }
        }
        return false;
    }
}
