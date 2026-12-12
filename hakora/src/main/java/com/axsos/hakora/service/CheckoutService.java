package com.axsos.hakora.service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.stereotype.Service;

import com.axsos.hakora.dto.CartSellerGroup;
import com.axsos.hakora.dto.CheckoutForm;
import com.axsos.hakora.model.Address;
import com.axsos.hakora.model.Order;
import com.axsos.hakora.model.SellerProfile;
import com.axsos.hakora.model.User;

import jakarta.servlet.http.HttpSession;

/**
 * The checkout steps' rules. The buyer's choices live in the session (CheckoutForm);
 * the cart itself comes from CartService (fresh from the database every time).
 *
 * Step ٢:
 *   part 1 – for every seller in the cart the buyer chooses «توصيل» (DELIVERY) or «استلام» (PICKUP),
 *            and only a method that seller offers;
 *   part 2 – if at least one order uses delivery: one of the buyer's OWN addresses,
 *            plus optional delivery instructions (at most 200 characters).
 */
@Service
public class CheckoutService {

    /** Session key of the CheckoutForm. */
    public static final String FORM_KEY = "checkout";
    /** Session key of the one-time code of the «تأكيد الطلب» form (against a double submit). */
    public static final String PLACE_TOKEN_KEY = "checkoutPlaceToken";
    /** Session key of the ids of the orders just placed (List<Long>), read by the confirmation page. */
    public static final String PLACED_KEY = "placedOrderIds";

    private final CartService cartService;
    private final AddressService addressService;

    public CheckoutService(CartService cartService, AddressService addressService) {
        this.cartService = cartService;
        this.addressService = addressService;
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
    public String cartProblem(List<CartSellerGroup> groups, User shopper) {
        if (groups.isEmpty()) {
            return "سلتك فارغة. أضف منتجات قبل إتمام الشراء.";
        }
        // A seller can't buy from their own store (the cart is grouped by seller, so check each group).
        for (CartSellerGroup group : groups) {
            SellerProfile seller = group.getSeller();
            if (seller != null && seller.getUser() != null && shopper != null
                    && seller.getUser().getId().equals(shopper.getId())) {
                return CartService.OWN_PRODUCT_ERROR;
            }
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
     * Saves the choices in the session. Only the sellers that are in the cart now are kept, and only
     * methods the seller offers, so a removed seller or a wrong value never stays behind.
     */
    public void saveMethods(HttpSession session, List<CartSellerGroup> groups, Map<Long, String> chosen) {
        CheckoutForm form = getForm(session);
        Map<Long, String> methods = new HashMap<>();
        for (CartSellerGroup group : groups) {
            SellerProfile seller = group.getSeller();
            String method = chosen.get(seller.getId());
            if (isOffered(seller, method)) {
                methods.put(seller.getId(), method);
            }
        }
        form.setMethods(methods);
        // The payment method depends on these methods: step ٣ must be confirmed again.
        form.setPayments(new HashMap<>());
    }

    /** true when at least one order uses delivery – then step ٢ needs an address. */
    public boolean usesDelivery(Map<Long, String> methods) {
        for (String method : methods.values()) {
            if (Order.DELIVERY.equals(method)) {
                return true;
            }
        }
        return false;
    }

    /* ======================= Step ٢: delivery address ======================= */

    /**
     * The saved address, only if it still exists and still belongs to this buyer
     * (it may have been deleted in «عناويني» meanwhile). Otherwise null.
     */
    public Address savedAddress(HttpSession session, Long buyerId) {
        Long addressId = getForm(session).getAddressId();
        if (addressId == null) {
            return null;
        }
        return addressService.getAddress(addressId, buyerId);
    }

    /**
     * Delivery used -> an address must be chosen AND belong to this buyer
     * (the browser could send another buyer's address id).
     *
     * @return null when valid, otherwise the error message
     */
    public String validateAddress(Map<Long, String> methods, Long addressId, Long buyerId) {
        if (!usesDelivery(methods)) {
            return null; // every order is pickup: no address needed
        }
        if (addressId == null || addressService.getAddress(addressId, buyerId) == null) {
            return "اختر عنوان التوصيل.";
        }
        return null;
    }

    /** The instructions are optional, but at most 200 characters. @return null when valid. */
    public String validateInstructions(String instructions) {
        if (instructions != null && instructions.length() > CheckoutForm.MAX_INSTRUCTIONS) {
            return "اكتب " + CheckoutForm.MAX_INSTRUCTIONS + " حرف على الأكثر.";
        }
        return null;
    }

    /**
     * Saves the address and the instructions in the session.
     * The address id is only kept if it belongs to this buyer; empty instructions become null.
     */
    public void saveAddress(HttpSession session, Long addressId, String instructions, Long buyerId) {
        CheckoutForm form = getForm(session);
        if (addressId != null && addressService.getAddress(addressId, buyerId) != null) {
            form.setAddressId(addressId);
        } else {
            form.setAddressId(null);
        }
        form.setInstructions(cleanInstructions(instructions));
    }

    /** Trims the text; empty -> null. (The length is checked by validateInstructions.) */
    public String cleanInstructions(String instructions) {
        if (instructions == null) {
            return null;
        }
        String text = instructions.trim();
        if (text.isEmpty()) {
            return null;
        }
        return text;
    }

    /**
     * Step ٣ may only open when step ٢ is complete: every seller in the cart has a saved method that
     * the seller (still) offers, and – if delivery is used – the saved address is the buyer's own.
     *
     * @return null when step ٢ is complete, otherwise the message shown on step ٢
     */
    public String deliveryStepProblem(HttpSession session, List<CartSellerGroup> groups, Long buyerId) {
        CheckoutForm form = getForm(session);
        Map<Long, String> methods = savedMethods(form, groups);
        if (!validateMethods(groups, methods).isEmpty()
                || validateAddress(methods, form.getAddressId(), buyerId) != null) {
            return "أكمل خطوة التوصيل والعنوان أولاً.";
        }
        return null;
    }

    /** The saved method of every seller that is in the cart now (sellerId -> method, may be null). */
    public Map<Long, String> savedMethods(CheckoutForm form, List<CartSellerGroup> groups) {
        Map<Long, String> methods = new HashMap<>();
        for (CartSellerGroup group : groups) {
            Long sellerId = group.getSeller().getId();
            methods.put(sellerId, form.getMethod(sellerId));
        }
        return methods;
    }

    /* ======================= Step ٣: payment ======================= */

    /**
     * The ONLY payment method that fits a delivery method – the server decides it, never the browser:
     *   DELIVERY -> CASH_ON_DELIVERY («الدفع نقداً عند التوصيل»)
     *   PICKUP   -> CASH_ON_PICKUP   («الدفع نقداً عند الاستلام»)
     * There is no online payment: no payment gateway is connected to the project.
     */
    public String paymentFor(String method) {
        if (Order.PICKUP.equals(method)) {
            return Order.CASH_ON_PICKUP;
        }
        return Order.CASH_ON_DELIVERY;
    }

    /**
     * Checks the payment method sent for every order (sellerId -> value sent by the browser, may be null).
     *
     * @return sellerId -> error message; empty when every order has the fitting method
     */
    public Map<Long, String> validatePayments(List<CartSellerGroup> groups, Map<Long, String> methods,
                                              Map<Long, String> submitted) {
        Map<Long, String> errors = new HashMap<>();
        for (CartSellerGroup group : groups) {
            SellerProfile seller = group.getSeller();
            String method = methods.get(seller.getId());
            if (!paymentFor(method).equals(submitted.get(seller.getId()))) {
                String way = Order.PICKUP.equals(method) ? "الاستلام" : "التوصيل";
                errors.put(seller.getId(), "طريقة الدفع لطلب " + seller.getBusinessName()
                        + " لا تناسب طريقة " + way + ". اختر الطريقة المتاحة.");
            }
        }
        return errors;
    }

    /** Saves the fitting payment method of every order (decided on the server from the saved methods). */
    public void savePayments(HttpSession session, List<CartSellerGroup> groups) {
        CheckoutForm form = getForm(session);
        Map<Long, String> payments = new HashMap<>();
        for (CartSellerGroup group : groups) {
            Long sellerId = group.getSeller().getId();
            payments.put(sellerId, paymentFor(form.getMethod(sellerId)));
        }
        form.setPayments(payments);
    }

    /* ======================= Step ٤: review and place ======================= */

    /**
     * Step ٤ may only open when step ٣ is complete too: every seller in the cart has a saved payment
     * that fits its saved method. (Changing step ٢ clears the payments, so step ٣ must be confirmed again.)
     *
     * @return null when step ٣ is complete, otherwise the message shown on step ٣
     */
    public String paymentStepProblem(HttpSession session, List<CartSellerGroup> groups) {
        CheckoutForm form = getForm(session);
        for (CartSellerGroup group : groups) {
            Long sellerId = group.getSeller().getId();
            String saved = form.getPayments().get(sellerId);
            if (saved == null || !saved.equals(paymentFor(form.getMethod(sellerId)))) {
                return "أكمل خطوة الدفع أولاً.";
            }
        }
        return null;
    }

    /**
     * A new one-time code for the «تأكيد الطلب» form, kept in the session (PLACE_TOKEN_KEY).
     * Every opening of the review page gets a new one.
     */
    public String newPlaceToken(HttpSession session) {
        String token = UUID.randomUUID().toString();
        session.setAttribute(PLACE_TOKEN_KEY, token);
        return token;
    }

    /**
     * true only for the FIRST «تأكيد الطلب» with the code of the last review page; the code is used up.
     * A second click on the same button, or an old review page sent again (browser «back»), gets false,
     * so the same cart can never be placed twice.
     * Call it inside synchronized (session mutex), so two clicks at the same moment can't both get true.
     */
    public boolean usePlaceToken(HttpSession session, String token) {
        Object saved = session.getAttribute(PLACE_TOKEN_KEY);
        session.removeAttribute(PLACE_TOKEN_KEY);
        return saved != null && saved.equals(token);
    }

    /** "12" -> 12, anything else (empty, letters) -> null. */
    public Long parseId(String text) {
        if (text == null || text.trim().isEmpty()) {
            return null;
        }
        try {
            return Long.valueOf(text.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
