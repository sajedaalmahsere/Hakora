package com.axsos.hakora.config;

import java.util.Locale;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import com.axsos.hakora.model.User;
import com.axsos.hakora.repository.UserRepository;
import com.axsos.hakora.service.UserService;

/**
 * Creates the site's admin account when the app starts (same idea as CategorySeeder).
 *
 * The e-mail and password are NOT written in the code. They come from two environment variables:
 *   ADMIN_EMAIL and ADMIN_PASSWORD  (read in application.properties as hakora.admin.email / hakora.admin.password)
 *
 * - One of them is empty      -> nothing happens (one info line in the log).
 * - The e-mail already exists -> nothing happens (that user's role and password are NOT changed).
 * - Otherwise                 -> a new user «مدير الموقع» with role ADMIN and a BCrypt hash of the password.
 * The password is never written to the log.
 */
@Component
public class AdminSeeder implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(AdminSeeder.class);

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final String adminEmail;
    private final String adminPassword;

    /** Spring gives the repository, the BCrypt encoder and the two values from application.properties. */
    public AdminSeeder(UserRepository userRepository, PasswordEncoder passwordEncoder,
                       @Value("${hakora.admin.email:}") String adminEmail,
                       @Value("${hakora.admin.password:}") String adminPassword) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.adminEmail = adminEmail;
        this.adminPassword = adminPassword;
    }

    /** Runs once at startup: creates the admin account if it is configured and does not exist yet. */
    @Override
    public void run(String... args) {
        if (adminEmail == null || adminEmail.isBlank() || adminPassword == null || adminPassword.isBlank()) {
            log.info("Admin account not created: ADMIN_EMAIL or ADMIN_PASSWORD is not set.");
            return;
        }

        String email = adminEmail.trim().toLowerCase(Locale.ROOT);
        if (userRepository.existsByEmailIgnoreCase(email)) {
            return; // already there: leave it exactly as it is
        }

        String hash = passwordEncoder.encode(adminPassword);
        User admin = new User("مدير الموقع", email, hash, null, UserService.ROLE_ADMIN);
        userRepository.save(admin);
        log.info("Admin account created.");
    }
}
