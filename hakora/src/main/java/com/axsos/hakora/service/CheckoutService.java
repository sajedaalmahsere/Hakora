package com.axsos.hakora.service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.stereotype.Service;

import com.axsos.hakora.dto.CartSellerGroup;
import com.axsos.hakora.dto.CheckoutForm;
import com.axsos.hakora.model.Order;
import com.axsos.hakora.model.SellerProfile;

import jakarta.servlet.http.HttpSession;

/**
 * The checkout steps' rules. The buyer's choices live in the session (CheckoutForm);
 * the cart itself comes from CartService (fresh from the database every time).
 *
 * Step ٢ (this class, part 1): for every seller in the cart the buyer chooses
 * «توصيل» (DELIVERY) or «استلام» (PICKUP), and only a method that seller offers.
 */
@Service
public class CheckoutService {

    /** Session key of the CheckoutForm. */
    public static final String FORM_KEY = "checkout";

    private final CartService cartService;

    public CheckoutService(CartService cartService) {
        this.cartService = cartService;
    }

    /* ======================= Session data ======================= */

    /** The checkout choices of this session. Creates an empty one the first time. */
    public CheckoutForm getForm(HttpSession session) {
        Object form = session.getAttribute(FORM_KEY);
        if (form instanceof CheckoutForm) {
            return (CheckoutForm) form;
        }
        CheckoutForm newForm = new CheckoutForm();
        session.setAttribute(FORM_KEY, newForm);
        return newForm;
    }

    /** Forgets all checkout choices (after the orders were placed). */
    public void clear(HttpSession session) {
        session.removeAttribute(FORM_KEY);
    }

    /* ======================= Can checkout start? ======================= */

    /**
     * Step ١ (the cart) must be valid before any checkout step opens.
     *
     * @return null when the cart can be checked out, otherwise the message for the cart page
     */
    public String cartProblem(List<CartSellerGroup> groups) {
        if (groups.isEmpty()) {
            return "سلتك فارغة. أضف منتجات قبل إتمام الشراء.";
        }
        if (cartService.hasProblems(groups)) {
            return "بعض المنتجات في سلتك تحتاج إلى تعديل قبل إتمام الشراء.";
        }
        return null;
    }

    /* ======================= Step ٢: delivery or pickup ======================= */

    /** true when this seller offers this method ("DELIVERY" or "PICKUP"). Anything else -> false. */
    public boolean isOffered(SellerProfile seller, String method) {
        if (Order.DELIVERY.equals(method)) {
            return seller.isOffersDelivery();
        }
        if (Order.PICKUP.equals(method)) {
            return seller.isOffersPickup();
        }
        return false;
    }

    /**
     * The choice to show for every seller in the cart (sellerId -> method, or no entry):
     *   - the saved choice, if that seller still offers it;
     *   - otherwise, if the seller offers only one method, that method (pre-selected);
     *   - otherwise nothing (the buyer must choose).
     */
    public Map<Long, String> currentMethods(HttpSession session, List<CartSellerGroup> groups) {
        CheckoutForm form = getForm(session);
        Map<Long, String> result = new HashMap<>();
        for (CartSellerGroup group : groups) {
            SellerProfile seller = group.getSeller();
            String saved = form.getMethod(seller.getId());
            if (saved != null && isOffered(seller, saved)) {
                result.put(seller.getId(), saved);
            } else if (seller.isOffersDelivery() && !seller.isOffersPickup()) {
                result.put(seller.getId(), Order.DELIVERY);
            } else if (seller.isOffersPickup() && !seller.isOffersDelivery()) {
                result.put(seller.getId(), Order.PICKUP);
            }
        }
        return result;
    }

    /**
     * Checks the submitted choices (sellerId -> the value sent by the browser, may be null).
     * The browser can send anything, so every value is checked against what the seller offers.
     *
     * @return sellerId -> error message; empty when everything is valid
     */
    public Map<Long, String> validateMethods(List<CartSellerGroup> groups, Map<Long, String> chosen) {
        Map<Long, String> errors = new HashMap<>();
        for (CartSellerGroup group : groups) {
            SellerProfile seller = group.getSeller();
            String method = chosen.get(seller.getId());
            if (method == null || method.isEmpty()) {
                errors.put(seller.getId(), "اختر التوصيل أو الاستلام لهذا البائع.");
            } else if (Order.DELIVERY.equals(method) && !seller.isOffersDelivery()) {
                errors.put(seller.getId(), "هذا البائع لا يوفّر التوصيل.");
            } else if (Order.PICKUP.equals(method) && !seller.isOffersPickup()) {
                errors.put(seller.getId(), "هذا البائع لا يوفّر الاستلام.");
            } else if (!isOffered(seller, method)) {
                errors.put(seller.getId(), "اختر التوصيل أو الاستلام لهذا البائع."); // an unknown value
            }
        }
        return errors;
    }

    /**
     * Saves valid choices in the session. Only the sellers that are in the cart now are kept,
     * so a seller removed from the cart does not leave an old choice behind.
     */
    public void saveMethods(HttpSession session, List<CartSellerGroup> groups, Map<Long, String> chosen) {
        CheckoutForm form = getForm(session);
        Map<Long, String> methods = new HashMap<>();
        for (CartSellerGroup group : groups) {
            Long sellerId = group.getSeller().getId();
            methods.put(sellerId, chosen.get(sellerId));
        }
        form.setMethods(methods);
    }
}
