package com.axsos.hakora.controller;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.axsos.hakora.dto.CartSellerGroup;
import com.axsos.hakora.model.Category;
import com.axsos.hakora.model.User;
import com.axsos.hakora.service.CartService;
import com.axsos.hakora.service.CatalogService;
import com.axsos.hakora.service.CheckoutService;
import com.axsos.hakora.service.UserService;

import jakarta.servlet.http.HttpSession;

/**
 * Checkout steps ٢–٤ of "Cart & checkout · Desktop".
 *
 * Every route:
 *   - not signed in            -> /login (AuthInterceptor brings the buyer back afterwards)
 *   - signed in, not a buyer   -> home page
 *   - empty cart, or a cart item that must be fixed -> /cart with a message
 * The role is read from the database; every amount comes from CartService (PRODUCT.price).
 * Each POST checks the data, saves it in the session (CheckoutForm) and redirects.
 */
@Controller
public class CheckoutController {

    private final UserService userService;
    private final CartService cartService;
    private final CheckoutService checkoutService;
    private final CatalogService catalogService;

    public CheckoutController(UserService userService, CartService cartService,
                              CheckoutService checkoutService, CatalogService catalogService) {
        this.userService = userService;
        this.cartService = cartService;
        this.checkoutService = checkoutService;
        this.catalogService = catalogService;
    }

    /** Categories for the shared footer's «الفئات» column, added to every page of this controller. */
    @ModelAttribute("categories")
    public List<Category> categories() {
        return catalogService.getCategories();
    }

    /** The signed-in buyer, or null (not signed in, or not a buyer). */
    private User currentBuyer(HttpSession session) {
        Long userId = (Long) session.getAttribute("userId");
        if (userId == null) {
            return null;
        }
        return userService.getBuyer(userId);
    }

    /** Where to send someone who may not check out. */
    private String notBuyer(HttpSession session) {
        if (session.getAttribute("userId") == null) {
            return "redirect:/login";
        }
        return "redirect:/"; // signed in, but a seller
    }

    /* ======================= Step ٢: delivery or pickup ======================= */

    @GetMapping("/checkout/delivery")
    public String delivery(HttpSession session, Model model, RedirectAttributes flash) {
        User buyer = currentBuyer(session);
        if (buyer == null) {
            return notBuyer(session);
        }
        List<CartSellerGroup> groups = cartService.groupBySeller(session);
        String problem = checkoutService.cartProblem(groups);
        if (problem != null) {
            flash.addFlashAttribute("error", problem);
            return "redirect:/cart";
        }
        Map<Long, String> methods = checkoutService.currentMethods(session, groups);
        return showDelivery(buyer, groups, methods, new HashMap<>(), model);
    }

    /**
     * The «التالي» button of step ٢. The form sends one field per seller: method_<sellerId> = DELIVERY | PICKUP.
     * Errors -> the same page again with a red message under each seller that needs a choice.
     */
    @PostMapping("/checkout/delivery")
    public String saveDelivery(@RequestParam Map<String, String> params,
                               HttpSession session, Model model, RedirectAttributes flash) {
        User buyer = currentBuyer(session);
        if (buyer == null) {
            return notBuyer(session);
        }
        List<CartSellerGroup> groups = cartService.groupBySeller(session);
        String problem = checkoutService.cartProblem(groups);
        if (problem != null) {
            flash.addFlashAttribute("error", problem);
            return "redirect:/cart";
        }

        // Read only the sellers that are in the cart; anything else the browser sends is ignored.
        Map<Long, String> chosen = new HashMap<>();
        for (CartSellerGroup group : groups) {
            Long sellerId = group.getSeller().getId();
            chosen.put(sellerId, params.get("method_" + sellerId));
        }

        Map<Long, String> errors = checkoutService.validateMethods(groups, chosen);
        if (!errors.isEmpty()) {
            return showDelivery(buyer, groups, chosen, errors, model);
        }
        checkoutService.saveMethods(session, groups, chosen);

        // TODO (feature/checkout-payment): go to the next step -> return "redirect:/checkout/payment";
        // Until step ٣ exists, stay on step ٢ so the saved choices can be checked.
        flash.addFlashAttribute("success", "تم حفظ اختياراتك.");
        return "redirect:/checkout/delivery";
    }

    /** Fills the model of checkout-delivery.jsp. */
    private String showDelivery(User buyer, List<CartSellerGroup> groups, Map<Long, String> methods,
                                Map<Long, String> methodErrors, Model model) {
        model.addAttribute("buyer", buyer);
        model.addAttribute("groups", groups);
        model.addAttribute("cartTotal", cartService.cartTotal(groups));
        model.addAttribute("methods", methods);           // sellerId -> DELIVERY | PICKUP (selected card)
        model.addAttribute("methodErrors", methodErrors); // sellerId -> red message
        model.addAttribute("checkoutStep", 2);            // stepper: ٢ التوصيل والعنوان
        return "checkout-delivery.jsp";
    }
}
