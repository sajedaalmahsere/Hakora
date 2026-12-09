package com.axsos.hakora.service;

import java.util.Locale;
import java.util.Optional;
import java.util.Set;

import org.mindrot.jbcrypt.BCrypt;
import org.springframework.dao.DataIntegrityViolationException;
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
    private static final Set<String> SELLER_TYPES = Set.of("FARMER", "HOME_PRODUCER");

    /** Compared against when the email is unknown, so a failed login takes the same time either way. */
    private static final String DUMMY_HASH = BCrypt.hashpw("hakora-dummy-password", BCrypt.gensalt());

    private final UserRepository userRepository;

    public UserService(UserRepository userRepository) {
        this.userRepository = userRepository;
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

        String role = form.isSeller() ? ROLE_SELLER : ROLE_BUYER;
        String hash = BCrypt.hashpw(form.getPassword(), BCrypt.gensalt());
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

    /* ======================= Login ======================= */

    /** Returns the user when email + password match, otherwise empty. */
    @Transactional(readOnly = true)
    public Optional<User> authenticate(String email, String rawPassword) {
        if (email == null || rawPassword == null) {
            return Optional.empty();
        }
        Optional<User> user = userRepository.findByEmailIgnoreCase(normalizeEmail(email));
        String hash = user.map(User::getPassword).orElse(DUMMY_HASH);

        boolean matches;
        try {
            matches = BCrypt.checkpw(rawPassword, hash);
        } catch (IllegalArgumentException e) {
            matches = false; // stored value is not a BCrypt hash
        }
        return matches ? user : Optional.empty();
    }

    @Transactional(readOnly = true)
    public Optional<User> findById(Long id) {
        return id == null ? Optional.empty() : userRepository.findById(id);
    }

    /* ======================= Buyer account ======================= */

    /**
     * The signed-in user if their role (read from the database) is BUYER, otherwise null.
     */
    @Transactional(readOnly = true)
    public User getBuyer(Long userId) {
        Optional<User> user = findById(userId);
        if (user.isPresent() && ROLE_BUYER.equals(user.get().getRole())) {
            return user.get();
        }
        return null;
    }

            /**
     * The signed-in user if their role (read from the database) is SELLER and they have a store profile,
     * otherwise null.
     */
    @Transactional(readOnly = true)
    public User getSeller(Long userId) {
        Optional<User> user = findById(userId);
        if (user.isPresent() && ROLE_SELLER.equals(user.get().getRole()) && user.get().getSellerProfile() != null) {
            return user.get();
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
