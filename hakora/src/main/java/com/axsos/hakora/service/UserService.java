package com.axsos.hakora.service;

import java.util.Locale;
import java.util.Optional;
import java.util.Set;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.validation.Errors;

import com.axsos.hakora.dto.ProfileForm;
import com.axsos.hakora.dto.RegisterForm;
import com.axsos.hakora.model.SellerProfile;
import com.axsos.hakora.model.User;
import com.axsos.hakora.repository.UserRepository;

@Service
public class UserService {

    public static final String ROLE_BUYER = "BUYER";
    public static final String ROLE_SELLER = "SELLER";
    /** Only created by AdminSeeder at startup – never by the register form. */
    public static final String ROLE_ADMIN = "ADMIN";
    private static final Set<String> SELLER_TYPES = Set.of("FARMER", "HOME_PRODUCER");

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public UserService(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    /* ======================= Registration ======================= */

    /**
     * Checks that annotations on RegisterForm can't express:
     * password match, seller type, phone digits and a unique email.
     * Adds i18n error keys to {@code errors}.
     */
    public void validateRegistration(RegisterForm form, Errors errors) {
        if (form.getPassword() != null && form.getConfirmPassword() != null
                && !form.getConfirmPassword().isEmpty()
                && !form.getPassword().equals(form.getConfirmPassword())) {
            errors.rejectValue("confirmPassword", "mismatch", "err.passwordMismatch");
        }

        if (form.isSeller() && !SELLER_TYPES.contains(form.getSellerType())) {
            errors.rejectValue("sellerType", "required", "err.sellerTypeRequired");
        }

        if (form.getPhone() != null && !form.getPhone().isEmpty()) {
            String phone = form.getPhone();
            int digits = phone.replaceAll("\\D", "").length();
            if (!phone.matches("^\\+?[0-9 ()-]+$") || digits < 9 || digits > 15) {
                errors.rejectValue("phone", "invalid", "err.phoneInvalid");
            }
        }

        if (!errors.hasFieldErrors("email") && form.getEmail() != null
                && userRepository.existsByEmailIgnoreCase(form.getEmail())) {
            errors.rejectValue("email", "taken", "err.emailTaken");
        }
    }

    /**
     * Creates the user (and a SellerProfile for sellers) with a BCrypt-hashed password.
     * Call {@link #validateRegistration} first.
     *
     * @throws EmailTakenException if the email was registered in the meantime
     */
    @Transactional
    public User register(RegisterForm form) {
        String email = normalizeEmail(form.getEmail());
        if (userRepository.existsByEmailIgnoreCase(email)) {
            throw new EmailTakenException(email);
        }

        // Registration can only make a BUYER or a SELLER. Even if someone changes the form in DevTools
        // (for example role=ADMIN), anything that is not SELLER is saved as BUYER – never as ADMIN.
        String role;
        if (form.isSeller()) {
            role = ROLE_SELLER;
        } else {
            role = ROLE_BUYER;
        }
        String hash = passwordEncoder.encode(form.getPassword());
        User user = new User(form.getFullName(), email, hash, form.getPhone(), role);

        if (form.isSeller()) {
            // The register form has no business-name / delivery fields yet:
            // start with the seller's own name and no delivery/pickup options (editable later).
            SellerProfile profile = new SellerProfile(form.getSellerType(), form.getFullName(), null, false, false);
            profile.setUser(user);
            user.setSellerProfile(profile); // saved through User's cascade
        }

        try {
            return userRepository.saveAndFlush(user);
        } catch (DataIntegrityViolationException e) {
            // unique constraint on users.email hit by a parallel registration
            throw new EmailTakenException(email);
        }
    }

    /* ======================= Signed-in user ======================= */

    /**
     * The user with this email, or null. The signed-in user's email is principal.getName().
     * The login itself is checked by Spring Security (HakouraUserDetailsService + PasswordEncoder).
     */
    @Transactional(readOnly = true)
    public User findByEmail(String email) {
        if (email == null) {
            return null;
        }
        Optional<User> user = userRepository.findByEmailIgnoreCase(normalizeEmail(email));
        if (user.isEmpty()) {
            return null;
        }
        return user.get();
    }

    @Transactional(readOnly = true)
    public Optional<User> findById(Long id) {
        return id == null ? Optional.empty() : userRepository.findById(id);
    }

    /* ======================= Buyer account ======================= */

    /**
     * The signed-in user (found by their email = principal.getName()) if their role,
     * read from the database, is BUYER. Otherwise null.
     */
    @Transactional(readOnly = true)
    public User getBuyer(String email) {
        User user = findByEmail(email);
        if (user != null && ROLE_BUYER.equals(user.getRole())) {
            return user;
        }
        return null;
    }

    /**
     * The signed-in user who may SHOP (cart, checkout, my orders, my addresses):
     * role BUYER or SELLER, read from the database. Otherwise null.
     * A seller buys like a buyer, but never their own products (see CartService.isOwnProduct).
     */
    @Transactional(readOnly = true)
    public User getShopper(String email) {
        User user = findByEmail(email);
        if (user == null) {
            return null;
        }
        if (ROLE_BUYER.equals(user.getRole()) || ROLE_SELLER.equals(user.getRole())) {
            return user;
        }
        return null;
    }

    /**
     * The signed-in user (found by their email = principal.getName()) if their role,
     * read from the database, is SELLER and they have a store profile. Otherwise null.
     */
    @Transactional(readOnly = true)
    public User getSeller(String email) {
        User user = findByEmail(email);
        if (user != null && ROLE_SELLER.equals(user.getRole()) && user.getSellerProfile() != null) {
            return user;
        }
        return null;
    }

    /** Same rule as registration: 9 to 15 digits, spaces / dashes / + allowed. */
    public boolean isValidPhone(String phone) {
        if (phone == null || !phone.matches("^\\+?[0-9 ()-]+$")) {
            return false;
        }
        int digits = phone.replaceAll("\\D", "").length();
        return digits >= 9 && digits <= 15;
    }

    /** Saves the new name and phone. The email is never changed here. */
    @Transactional
    public User updateProfile(Long userId, ProfileForm form) {
        Optional<User> found = findById(userId);
        if (!found.isPresent()) {
            return null;
        }
        User user = found.get();
        user.setFullName(form.getFullName());
        user.setPhone(form.getPhone());
        return userRepository.save(user);
    }

    private static String normalizeEmail(String email) {
        return email == null ? null : email.trim().toLowerCase(Locale.ROOT);
    }
}
