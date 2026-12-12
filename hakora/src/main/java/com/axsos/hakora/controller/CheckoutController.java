package com.axsos.hakora.controller;

import java.security.Principal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import org.springframework.web.util.WebUtils;

import com.axsos.hakora.dto.AddressForm;
import com.axsos.hakora.dto.CartSellerGroup;
import com.axsos.hakora.dto.CheckoutForm;
import com.axsos.hakora.model.Address;
import com.axsos.hakora.model.Category;
import com.axsos.hakora.model.Order;
import com.axsos.hakora.model.User;
import com.axsos.hakora.service.AddressService;
import com.axsos.hakora.service.CartService;
import com.axsos.hakora.service.CatalogService;
import com.axsos.hakora.service.CheckoutService;
import com.axsos.hakora.service.OrderPlacementException;
import com.axsos.hakora.service.OrderService;
import com.axsos.hakora.service.UserService;

import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;

/**
 * Checkout steps ٢–٤ of "Cart & checkout · Desktop".
 *
 * Every route:
 *   - not signed in            -> /login (Spring Security brings the buyer back afterwards)
 *   - signed in, not a buyer or seller -> home page (a seller can buy, but never their own products)
 *   - empty cart, or a cart item that must be fixed -> /cart with a message
 * The role is read from the database; every amount comes from CartService (PRODUCT.price).
 * Each POST checks the data, saves it in the session (CheckoutForm) and redirects.
 *
 * Step ٢ is ONE form on checkout-delivery.jsp (methods, address, instructions):
 *   «التالي»                     -> POST /checkout/delivery (check everything, save, go on)
 *   «حفظ واستخدام هذا العنوان»   -> POST /checkout/address  (same form; saves the new / edited address,
 *                                   keeps the other choices, and comes back to step ٢)
 */
@Controller
public class CheckoutController {

    private final UserService userService;
    private final CartService cartService;
    private final CheckoutService checkoutService;
    private final AddressService addressService;
    private final CatalogService catalogService;
    private final OrderService orderService;

    public CheckoutController(UserService userService, CartService cartService, CheckoutService checkoutService,
                              AddressService addressService, CatalogService catalogService,
                              OrderService orderService) {
        this.userService = userService;
        this.cartService = cartService;
        this.checkoutService = checkoutService;
        this.addressService = addressService;
        this.catalogService = catalogService;
        this.orderService = orderService;
    }

    /** Categories for the shared footer's «الفئات» column, added to every page of this controller. */
    @ModelAttribute("categories")
    public List<Category> categories() {
        return catalogService.getCategories();
    }

    /** The signed-in shopper (a buyer, or a seller buying from other sellers), or null. */
    private User currentBuyer(Principal principal) {
        if (principal == null) {
            return null;
        }
        return userService.getShopper(principal.getName()); // principal.getName() is the email
    }

    /** Where to send someone who may not check out. */
    private String notBuyer() {
        return "redirect:/"; // only a second safety net: SecurityConfig already sends signed-out users to /login and shows the 403 page to the other role
    }

    /** method_<sellerId> fields of the form -> sellerId -> value (only the sellers in the cart). */
    private Map<Long, String> readMethods(List<CartSellerGroup> groups, Map<String, String> params) {
        Map<Long, String> chosen = new HashMap<>();
        for (CartSellerGroup group : groups) {
            Long sellerId = group.getSeller().getId();
            chosen.put(sellerId, params.get("method_" + sellerId));
        }
        return chosen;
    }

    /* ======================= Step ٢: delivery or pickup + address ======================= */

    /**
     * Shows step ٢ with the saved choices.
     * ?edit=<addressId> opens the address form with that address (used when JavaScript is off;
     * with JavaScript the «تعديل» button fills the form without reloading).
     */
    @GetMapping("/checkout/delivery")
    public String delivery(@RequestParam(value = "edit", required = false) String edit,
                           Principal principal, HttpSession session, Model model, RedirectAttributes flash) {
        User buyer = currentBuyer(principal);
        if (buyer == null) {
            return notBuyer();
        }
        List<CartSellerGroup> groups = cartService.groupBySeller(session);
        String problem = checkoutService.cartProblem(groups, buyer);
        if (problem != null) {
            flash.addFlashAttribute("error", problem);
            return "redirect:/cart";
        }

        Map<Long, String> methods = checkoutService.currentMethods(session, groups);
        Address saved = checkoutService.savedAddress(session, buyer.getId());
        Long addressId = saved == null ? null : saved.getId();
        fillDeliveryPage(model, buyer, groups, methods, addressId, checkoutService.getForm(session).getInstructions());

        Long editId = checkoutService.parseId(edit);
        Address toEdit = editId == null ? null : addressService.getAddress(editId, buyer.getId()); // only own addresses
        if (toEdit != null) {
            model.addAttribute("addressForm", addressService.toForm(toEdit));
            model.addAttribute("editAddressId", toEdit.getId());
            model.addAttribute("editorOpen", true);
        } else {
            model.addAttribute("addressForm", new AddressForm());
            // No saved address yet: open the form straight away (only shown when delivery is used).
            model.addAttribute("editorOpen", addressService.getAddresses(buyer.getId()).isEmpty());
        }
        return "checkout-delivery.jsp";
    }

    /**
     * «التالي» of step ٢. Checks: a method per seller (one the seller offers); if delivery is used,
     * one of the buyer's own addresses; instructions at most 200 characters.
     * Errors -> the same page again with the red messages and everything the buyer chose.
     */
    @PostMapping("/checkout/delivery")
    public String saveDelivery(@RequestParam Map<String, String> params,
                               Principal principal, HttpSession session, Model model, RedirectAttributes flash) {
        User buyer = currentBuyer(principal);
        if (buyer == null) {
            return notBuyer();
        }
        List<CartSellerGroup> groups = cartService.groupBySeller(session);
        String problem = checkoutService.cartProblem(groups, buyer);
        if (problem != null) {
            flash.addFlashAttribute("error", problem);
            return "redirect:/cart";
        }

        Map<Long, String> chosen = readMethods(groups, params); // anything else the browser sends is ignored
        Long addressId = checkoutService.parseId(params.get("addressId"));
        String instructions = checkoutService.cleanInstructions(params.get("instructions"));

        Map<Long, String> methodErrors = checkoutService.validateMethods(groups, chosen);
        String addressError = checkoutService.validateAddress(chosen, addressId, buyer.getId());
        String instructionsError = checkoutService.validateInstructions(instructions);

        if (!methodErrors.isEmpty() || addressError != null || instructionsError != null) {
            fillDeliveryPage(model, buyer, groups, chosen, addressId, instructions);
            model.addAttribute("methodErrors", methodErrors);
            model.addAttribute("addressError", addressError);
            model.addAttribute("instructionsError", instructionsError);
            model.addAttribute("addressForm", new AddressForm());
            model.addAttribute("editorOpen", addressService.getAddresses(buyer.getId()).isEmpty());
            return "checkout-delivery.jsp";
        }

        checkoutService.saveMethods(session, groups, chosen);
        if (checkoutService.usesDelivery(chosen)) {
            checkoutService.saveAddress(session, addressId, instructions, buyer.getId());
        } else {
            checkoutService.saveAddress(session, null, null, buyer.getId()); // every order is pickup
        }

        return "redirect:/checkout/payment";
    }

    /**
     * «حفظ واستخدام هذا العنوان»: the same step ٢ form, sent here with formaction.
     *   editAddressId empty -> a new address for this buyer
     *   editAddressId set   -> update that address, only if it is this buyer's
     * The saved address becomes the selected one. The methods and instructions on the page are kept.
     */
    @PostMapping("/checkout/address")
    public String saveCheckoutAddress(@Valid @ModelAttribute("addressForm") AddressForm form, BindingResult result,
                                      @RequestParam Map<String, String> params,
                                      Principal principal, HttpSession session, Model model, RedirectAttributes flash) {
        User buyer = currentBuyer(principal);
        if (buyer == null) {
            return notBuyer();
        }
        List<CartSellerGroup> groups = cartService.groupBySeller(session);
        String problem = checkoutService.cartProblem(groups, buyer);
        if (problem != null) {
            flash.addFlashAttribute("error", problem);
            return "redirect:/cart";
        }

        Long editId = checkoutService.parseId(params.get("editAddressId"));
        if (editId != null && addressService.getAddress(editId, buyer.getId()) == null) {
            return "redirect:/checkout/delivery"; // not found, or another buyer's address: change nothing
        }
        if (!result.hasFieldErrors("city") && !addressService.isKnownCity(form.getCity())) {
            result.rejectValue("city", "unknown", "اختر المدينة.");
        }

        Map<Long, String> chosen = readMethods(groups, params);
        Long selectedId = checkoutService.parseId(params.get("addressId"));
        String instructions = checkoutService.cleanInstructions(params.get("instructions"));

        if (result.hasErrors()) {
            fillDeliveryPage(model, buyer, groups, chosen, selectedId, instructions);
            model.addAttribute("addressErrors", fieldErrors(result)); // field -> message
            model.addAttribute("editAddressId", editId);
            model.addAttribute("editorOpen", true);
            return "checkout-delivery.jsp";
        }

        Address saved;
        if (editId == null) {
            saved = addressService.create(form, buyer);
            flash.addFlashAttribute("success", "تمت إضافة العنوان.");
        } else {
            saved = addressService.update(editId, form, buyer.getId());
            flash.addFlashAttribute("success", "تم حفظ تعديلات العنوان.");
        }

        // Keep what the buyer already chose on the page, and use the saved address.
        checkoutService.saveMethods(session, groups, chosen);
        checkoutService.saveAddress(session, saved.getId(), instructions, buyer.getId());
        return "redirect:/checkout/delivery";
    }

    /* ======================= Step ٣: payment ======================= */

    /** Step ٣. Opens only when step ٢ is complete (otherwise back to step ٢ with a message). */
    @GetMapping("/checkout/payment")
    public String payment(Principal principal, HttpSession session, Model model, RedirectAttributes flash) {
        User buyer = currentBuyer(principal);
        if (buyer == null) {
            return notBuyer();
        }
        List<CartSellerGroup> groups = cartService.groupBySeller(session);
        String problem = checkoutService.cartProblem(groups, buyer);
        if (problem != null) {
            flash.addFlashAttribute("error", problem);
            return "redirect:/cart";
        }
        String stepProblem = checkoutService.deliveryStepProblem(session, groups, buyer.getId());
        if (stepProblem != null) {
            flash.addFlashAttribute("error", stepProblem);
            return "redirect:/checkout/delivery";
        }
        fillPaymentPage(model, buyer, groups, session);
        model.addAttribute("paymentErrors", new HashMap<Long, String>());
        return "checkout-payment.jsp";
    }

    /**
     * «التالي» of step ٣. The form sends payment_<sellerId> for every order. The server decides the
     * fitting method from the saved delivery method; a different value (e.g. the disabled online
     * payment) -> the same page with a red message under that order.
     */
    @PostMapping("/checkout/payment")
    public String savePayment(@RequestParam Map<String, String> params,
                              Principal principal, HttpSession session, Model model, RedirectAttributes flash) {
        User buyer = currentBuyer(principal);
        if (buyer == null) {
            return notBuyer();
        }
        List<CartSellerGroup> groups = cartService.groupBySeller(session);
        String problem = checkoutService.cartProblem(groups, buyer);
        if (problem != null) {
            flash.addFlashAttribute("error", problem);
            return "redirect:/cart";
        }
        String stepProblem = checkoutService.deliveryStepProblem(session, groups, buyer.getId());
        if (stepProblem != null) {
            flash.addFlashAttribute("error", stepProblem);
            return "redirect:/checkout/delivery";
        }

        Map<Long, String> methods = checkoutService.savedMethods(checkoutService.getForm(session), groups);
        Map<Long, String> submitted = new HashMap<>();
        for (CartSellerGroup group : groups) {
            Long sellerId = group.getSeller().getId();
            submitted.put(sellerId, params.get("payment_" + sellerId));
        }
        Map<Long, String> errors = checkoutService.validatePayments(groups, methods, submitted);
        if (!errors.isEmpty()) {
            fillPaymentPage(model, buyer, groups, session);
            model.addAttribute("paymentErrors", errors);
            return "checkout-payment.jsp";
        }
        checkoutService.savePayments(session, groups);
        return "redirect:/checkout/review";
    }

    /** Everything checkout-payment.jsp needs, except the error messages. */
    private void fillPaymentPage(Model model, User buyer, List<CartSellerGroup> groups, HttpSession session) {
        CheckoutForm form = checkoutService.getForm(session);
        Map<Long, String> methods = checkoutService.savedMethods(form, groups);
        Map<Long, String> payments = new HashMap<>(); // sellerId -> the only fitting payment method
        for (CartSellerGroup group : groups) {
            Long sellerId = group.getSeller().getId();
            payments.put(sellerId, checkoutService.paymentFor(methods.get(sellerId)));
        }
        boolean delivery = checkoutService.usesDelivery(methods);

        model.addAttribute("buyer", buyer);
        model.addAttribute("groups", groups);
        model.addAttribute("cartTotal", cartService.cartTotal(groups));
        model.addAttribute("methods", methods);
        model.addAttribute("payments", payments);
        model.addAttribute("deliveryAddress", delivery ? checkoutService.savedAddress(session, buyer.getId()) : null);
        model.addAttribute("checkoutStep", 3); // stepper: ٣ الدفع
    }

    /* ======================= Step ٤: review and place ======================= */

    /**
     * Step ٤. Opens only when steps ٢ and ٣ are complete (otherwise back to that step with a message).
     * Every opening gets a new one-time code for the «تأكيد الطلب» form.
     */
    @GetMapping("/checkout/review")
    public String review(Principal principal, HttpSession session, Model model, RedirectAttributes flash) {
        User buyer = currentBuyer(principal);
        if (buyer == null) {
            return notBuyer();
        }
        List<CartSellerGroup> groups = cartService.groupBySeller(session);
        String redirect = stepRedirect(session, groups, buyer, flash);
        if (redirect != null) {
            return redirect;
        }

        CheckoutForm form = checkoutService.getForm(session);
        Map<Long, String> methods = checkoutService.savedMethods(form, groups);
        model.addAttribute("buyer", buyer);
        model.addAttribute("groups", groups);
        model.addAttribute("cartTotal", cartService.cartTotal(groups));
        model.addAttribute("methods", methods);
        model.addAttribute("payments", form.getPayments());
        model.addAttribute("deliveryAddress",
                checkoutService.usesDelivery(methods) ? checkoutService.savedAddress(session, buyer.getId()) : null);
        model.addAttribute("instructions", form.getInstructions());
        model.addAttribute("placeToken", checkoutService.newPlaceToken(session));
        model.addAttribute("checkoutStep", 4); // stepper: ٤ المراجعة
        return "checkout-review.jsp";
    }

    /**
     * «تأكيد الطلب · [total] ₪». Places one order per seller (OrderService.placeOrders, one transaction).
     *
     *   success -> the cart and the checkout data are cleared, the new order ids go into the session,
     *              and the buyer is redirected (redirect after POST: «refresh» can't send it again);
     *   failure -> nothing was saved and the cart is kept; back to the review page with the red message
     *              and «لم تُفرَّغ سلتك، يمكنك المحاولة مرة أخرى.» (or to the cart, when an item must be fixed there).
     *
     * Double submit: the button is disabled while sending, and on the server the one-time code
     * (placeToken) works only once. Both clicks are handled one after the other (session lock).
     */
    @PostMapping("/checkout/place")
    public String place(@RequestParam(value = "placeToken", required = false) String placeToken,
                        Principal principal, HttpSession session, RedirectAttributes flash) {
        User buyer = currentBuyer(principal);
        if (buyer == null) {
            return notBuyer();
        }
        synchronized (WebUtils.getSessionMutex(session)) {
            if (!checkoutService.usePlaceToken(session, placeToken)) {
                // The second click, or an old review page: never place the cart again.
                if (cartService.getCart(session).isEmpty() && session.getAttribute(CheckoutService.PLACED_KEY) != null) {
                    return placedRedirect(); // the first click already placed the orders
                }
                return "redirect:/checkout/review"; // shows the current cart to confirm again
            }

            if (cartService.groupBySeller(session).isEmpty()) {
                flash.addFlashAttribute("error", "سلتك فارغة. أضف منتجات قبل إتمام الشراء.");
                return "redirect:/cart";
            }

            // placeOrders checks everything again (products, stock, methods, payments, address)
            // and says exactly what is wrong, so there is no separate check here.
            List<Long> orderIds;
            try {
                orderIds = orderService.placeOrders(buyer, cartService.getCart(session),
                        checkoutService.getForm(session));
            } catch (OrderPlacementException e) {
                return placeFailed(e.getMessage(), buyer, session, flash);
            } catch (DataAccessException e) {
                return placeFailed("تعذّر إرسال الطلب بسبب خطأ غير متوقع.", buyer, session, flash);
            }

            // Only now, after the orders were saved: empty the cart and forget the checkout choices.
            cartService.clearCart(session);
            checkoutService.clear(session);
            session.setAttribute(CheckoutService.PLACED_KEY, orderIds);
            return placedRedirect();
        }
    }

    /** Where the buyer goes after the orders were placed. */
    private String placedRedirect() {
        return "redirect:/orders/confirmation";
    }

    /* ======================= Confirmation ======================= */

    /**
     * «تم إرسال طلبك!» – the orders just placed (ids saved in the session by POST /checkout/place).
     * Only the signed-in buyer's own orders are shown; no ids (or none of them is this buyer's)
     * -> «طلباتي». The ids stay in the session, so reloading the page shows it again.
     */
    @GetMapping("/orders/confirmation")
    public String confirmation(Principal principal, HttpSession session, Model model) {
        User buyer = currentBuyer(principal);
        if (buyer == null) {
            return notBuyer();
        }
        List<Long> orderIds = placedOrderIds(session);
        List<Order> orders = orderService.getPlacedOrders(orderIds, buyer.getId());
        if (orders.isEmpty()) {
            return "redirect:/buyer/orders";
        }
        model.addAttribute("buyer", buyer);
        model.addAttribute("orders", orders);
        return "order-confirmation.jsp";
    }

    /** The ids saved after placing (an empty list when there are none). */
    private List<Long> placedOrderIds(HttpSession session) {
        List<Long> ids = new ArrayList<>();
        Object saved = session.getAttribute(CheckoutService.PLACED_KEY);
        if (saved instanceof List) {
            for (Object id : (List<?>) saved) {
                if (id instanceof Long) {
                    ids.add((Long) id);
                }
            }
        }
        return ids;
    }

    /**
     * Placing failed: nothing was saved and the cart is kept.
     * Normally back to the review page with the red message. But when the problem must be fixed in an
     * earlier step (less stock -> the cart; a method the seller stopped offering or a deleted address ->
     * step ٢), the review page can't open, so the buyer goes straight to that step with the same message.
     */
    private String placeFailed(String message, User buyer, HttpSession session, RedirectAttributes flash) {
        String keptCart = message + " لم تُفرَّغ سلتك، يمكنك المحاولة مرة أخرى.";
        List<CartSellerGroup> groups = cartService.groupBySeller(session);
        if (checkoutService.cartProblem(groups, buyer) != null) {
            flash.addFlashAttribute("error", keptCart);
            return "redirect:/cart";
        }
        if (checkoutService.deliveryStepProblem(session, groups, buyer.getId()) != null) {
            flash.addFlashAttribute("error", keptCart);
            return "redirect:/checkout/delivery";
        }
        if (checkoutService.paymentStepProblem(session, groups) != null) {
            flash.addFlashAttribute("error", keptCart);
            return "redirect:/checkout/payment";
        }
        flash.addFlashAttribute("placeError", message);
        return "redirect:/checkout/review";
    }

    /**
     * The checks before the review page opens: a cart that can be checked out, step ٢ and step ٣ complete.
     *
     * @return null when step ٤ may open, otherwise the redirect (with its message)
     */
    private String stepRedirect(HttpSession session, List<CartSellerGroup> groups, User buyer, RedirectAttributes flash) {
        String problem = checkoutService.cartProblem(groups, buyer);
        if (problem != null) {
            flash.addFlashAttribute("error", problem);
            return "redirect:/cart";
        }
        problem = checkoutService.deliveryStepProblem(session, groups, buyer.getId());
        if (problem != null) {
            flash.addFlashAttribute("error", problem);
            return "redirect:/checkout/delivery";
        }
        problem = checkoutService.paymentStepProblem(session, groups);
        if (problem != null) {
            flash.addFlashAttribute("error", problem);
            return "redirect:/checkout/payment";
        }
        return null;
    }

    /** The first error message of each field: "city" -> «اختر المدينة.» … */
    private Map<String, String> fieldErrors(BindingResult result) {
        Map<String, String> errors = new HashMap<>();
        for (FieldError error : result.getFieldErrors()) {
            if (!errors.containsKey(error.getField())) {
                errors.put(error.getField(), error.getDefaultMessage());
            }
        }
        return errors;
    }

    /** Everything checkout-delivery.jsp needs, except the error messages and the address form. */
    private void fillDeliveryPage(Model model, User buyer, List<CartSellerGroup> groups, Map<Long, String> methods,
                                  Long addressId, String instructions) {
        boolean delivery = checkoutService.usesDelivery(methods);
        Address selected = addressId == null ? null : addressService.getAddress(addressId, buyer.getId());

        model.addAttribute("buyer", buyer);
        model.addAttribute("groups", groups);
        model.addAttribute("cartTotal", cartService.cartTotal(groups));
        model.addAttribute("methods", methods);                     // sellerId -> DELIVERY | PICKUP (selected card)
        model.addAttribute("usesDelivery", delivery);               // show «عنوان التوصيل»?
        model.addAttribute("addresses", addressService.getAddresses(buyer.getId())); // only this buyer's
        model.addAttribute("selectedAddressId", selected == null ? null : selected.getId());
        model.addAttribute("deliveryAddress", delivery ? selected : null); // summary «التوصيل إلى»
        model.addAttribute("instructions", instructions);
        model.addAttribute("maxInstructions", CheckoutForm.MAX_INSTRUCTIONS);
        model.addAttribute("cities", AddressService.CITIES);
        model.addAttribute("checkoutStep", 2);                      // stepper: ٢ التوصيل والعنوان
    }
}
