package com.axsos.hakora.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.HttpStatusEntryPoint;
import org.springframework.security.web.authentication.LoginUrlAuthenticationEntryPoint;
import org.springframework.security.web.csrf.XorCsrfTokenRequestAttributeHandler;
import org.springframework.security.web.savedrequest.HttpSessionRequestCache;
import org.springframework.security.web.servlet.util.matcher.PathPatternRequestMatcher;
import org.springframework.security.web.util.matcher.AndRequestMatcher;
import org.springframework.security.web.util.matcher.AnyRequestMatcher;
import org.springframework.security.web.util.matcher.NegatedRequestMatcher;
import org.springframework.security.web.util.matcher.OrRequestMatcher;
import org.springframework.security.web.util.matcher.RequestHeaderRequestMatcher;
import org.springframework.security.web.util.matcher.RequestMatcher;

import jakarta.servlet.DispatcherType;

/**
 * Spring Security setup: who may open which URL, the login form and the logout.
 * Spring Security 7 only accepts this "lambda" style (auth -> ...), so the lambdas are used here only.
 */
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    private final LoginSuccessHandler loginSuccessHandler;

    public SecurityConfig(LoginSuccessHandler loginSuccessHandler) {
        this.loginSuccessHandler = loginSuccessHandler;
    }

    /**
     * Hashes new passwords with BCrypt. It also reads the "$2a$..." hashes that jbcrypt saved before,
     * so existing users can still log in with their old password.
     */
    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {

        // Which URLs are open to everyone, and which need a signed-in user.
        http.authorizeHttpRequests(auth -> auth
                // A controller returns "page.jsp" and Tomcat FORWARDs to the JSP; error pages use ERROR.
                // Without this line every JSP view would be blocked.
                .dispatcherTypeMatchers(DispatcherType.FORWARD, DispatcherType.ERROR).permitAll()
                // Public pages
                .requestMatchers("/", "/vision", "/products", "/products/*").permitAll()
                .requestMatchers("/login", "/register", "/error").permitAll()
                // Static files and uploaded product images
                .requestMatchers("/css/**", "/js/**", "/img/**", "/uploads/products/**").permitAll()
                // Health certificates are PRIVATE files (never permitAll, and their folder is not served):
                // the admin opens any store's, a seller opens only their own (the URL has no id).
                .requestMatchers("/admin/sellers/*/certificate").hasRole("ADMIN")
                .requestMatchers("/seller/store/certificate").hasRole("SELLER")
                // Admin dashboard (read-only): only the ADMIN account. ADMIN is NOT added to the rules below,
                // so the admin can't use the cart, checkout, buyer or seller pages (they get the 403 page).
                .requestMatchers("/admin", "/admin/**").hasRole("ADMIN")
                // Seller pages: only SELLER accounts
                .requestMatchers("/seller/**").hasRole("SELLER")
                // Buyer dashboard and profile: only BUYER accounts (a seller has their own dashboard and store profile).
                // These two must come BEFORE "/buyer/**" below, because the first matching rule wins.
                .requestMatchers("/buyer/dashboard", "/buyer/profile").hasRole("BUYER")
                // Shopping: cart, checkout, the order confirmation, my orders and my addresses.
                // A seller can buy from other sellers too, so both roles are allowed here.
                .requestMatchers("/cart", "/cart/**", "/checkout/**", "/orders/confirmation", "/buyer/**")
                        .hasAnyRole("BUYER", "SELLER")
                // Everything else (for example /dashboard) needs a login, any role
                .anyRequest().authenticated());

        // Login: our own page GET /login shows the form; Spring checks the POST /login itself.
        http.formLogin(form -> form
                .loginPage("/login")
                .loginProcessingUrl("/login")
                .usernameParameter("email")
                .passwordParameter("password")
                .successHandler(loginSuccessHandler) // back to the page that needed a login, otherwise "/"
                .failureUrl("/login?error")
                .permitAll());

        // Logout: a POST /logout form (with the CSRF field) ends the session.
        http.logout(logout -> logout
                .logoutUrl("/logout")
                .logoutSuccessUrl("/login?logout")
                .permitAll());

        // A signed-out user opens a protected URL:
        //  - a background request (X-Requested-With: XMLHttpRequest, from order-live.js / notifications.js)
        //    or any /api/... URL gets "401", so the script simply stops asking;
        //  - every other request is sent to the login page.
        RequestMatcher backgroundRequest = new RequestHeaderRequestMatcher("X-Requested-With", "XMLHttpRequest");
        RequestMatcher apiRequest = PathPatternRequestMatcher.withDefaults().matcher("/api/**");
        http.exceptionHandling(exceptions -> exceptions
                .defaultAuthenticationEntryPointFor(
                        new HttpStatusEntryPoint(HttpStatus.UNAUTHORIZED),
                        new OrRequestMatcher(backgroundRequest, apiRequest))
                .defaultAuthenticationEntryPointFor(
                        new LoginUrlAuthenticationEntryPoint("/login"),
                        AnyRequestMatcher.INSTANCE)
                // Signed in, but the wrong role (a buyer on /seller/..., a seller on /cart):
                // status 403 and our page. Spring forwards to the JSP directly, so there is no /403 URL.
                .accessDeniedPage("/WEB-INF/403.jsp"));

        // "The page that needed a login": Spring remembers it and LoginSuccessHandler goes back to it.
        // Only a real page the user opened is remembered (GET, not /api/..., not a background request,
        // not the favicon). Otherwise the bell's polling (GET /api/notifications/unread-count) was
        // remembered when the session ended, and after the next login the user saw the raw JSON "0".
        HttpSessionRequestCache requestCache = new HttpSessionRequestCache();
        requestCache.setRequestMatcher(new AndRequestMatcher(
                PathPatternRequestMatcher.withDefaults().matcher(HttpMethod.GET, "/**"),
                new NegatedRequestMatcher(apiRequest),
                new NegatedRequestMatcher(backgroundRequest),
                new NegatedRequestMatcher(PathPatternRequestMatcher.withDefaults().matcher("/favicon.ico"))));
        http.requestCache(cache -> cache.requestCache(requestCache));

        // CSRF protection stays ON. Every POST form sends the hidden _csrf field.
        // The token is created at the start of each request (not later while the JSP is being written),
        // because by then the page may already be sent and the session could not be created any more.
        XorCsrfTokenRequestAttributeHandler csrfHandler = new XorCsrfTokenRequestAttributeHandler();
        csrfHandler.setCsrfRequestAttributeName(null);
        http.csrf(csrf -> csrf.csrfTokenRequestHandler(csrfHandler));

        return http.build();
    }
}
