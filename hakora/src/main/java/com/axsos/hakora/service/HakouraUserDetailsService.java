package com.axsos.hakora.service;

import java.util.Locale;
import java.util.Optional;

import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.axsos.hakora.model.User;
import com.axsos.hakora.repository.UserRepository;

/**
 * Spring Security calls this when someone logs in: "who is this email, and what is their password hash?".
 * Spring then checks the typed password against the hash itself (with the PasswordEncoder from SecurityConfig).
 */
@Service
public class HakouraUserDetailsService implements UserDetailsService {

    private final UserRepository userRepository;

    public HakouraUserDetailsService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Override
    @Transactional(readOnly = true)
    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        if (email == null || email.isBlank()) {
            throw new UsernameNotFoundException("No email given");
        }

        // Same as registration: emails are saved trimmed and in lower case.
        Optional<User> found = userRepository.findByEmailIgnoreCase(email.trim().toLowerCase(Locale.ROOT));
        if (found.isEmpty()) {
            throw new UsernameNotFoundException("No user with this email");
        }
        User user = found.get();

        // The role is saved as "BUYER" or "SELLER". .roles() adds the "ROLE_" prefix itself.
        String role = user.getRole();
        if (role == null || role.isBlank()) {
            throw new UsernameNotFoundException("This account has no role");
        }

        // Full class name, because our model class is also called User.
        return org.springframework.security.core.userdetails.User.withUsername(user.getEmail())
                .password(user.getPassword())
                .roles(role)
                .build();
    }
}
