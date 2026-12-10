package com.axsos.hakora.controller;

import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.axsos.hakora.dto.CartSellerGroup;
import com.axsos.hakora.model.Category;
import com.axsos.hakora.model.User;
import com.axsos.hakora.service.CartService;
import com.axsos.hakora.service.CatalogService;
import com.axsos.hakora.service.UserService;

import jakarta.servlet.http.HttpSession;

/**
 * Checkout (WEB-INF/checkout.jsp).
 *
 * Step 1 of the checkout work: who may open the page, and what it shows.
 *   - not signed in            -> /login (and back to /checkout after login, see WebConfig)
 *   - signed in, not a buyer   -> the page shows «حساب البائع لا يمكنه الشراء»
 *   - empty cart / cart with a problem (sold out, hidden, over stock) -> back to /cart with a message
 *   - otherwise                -> one read-only section per seller + the order summary
 *
 * The role is always read from the database, never from the session or a form.
 * All prices come from CartService, which reads PRODUCT.price fresh from the database.
 */
@Controller
public class CheckoutController {

    private final UserService userService;
    private final CartService cartService;
    private final CatalogService catalogService;

    public CheckoutController(UserService userService, CartService cartService, CatalogService catalogService) {
        this.userService = userService;
        this.cartService = cartService;
        this.catalogService = catalogService;
    }

    /** Categories for the shared footer's «الفئات» column, added to every page of this controller. */
    @ModelAttribute("categories")
    public List<Category> categories() {
        return catalogService.getCategories();
    }

    @GetMapping("/checkout")
    public String checkout(HttpSession session, Model model, RedirectAttributes flash) {
        Long userId = (Long) session.getAttribute("userId");
        if (userId == null) {
            return "redirect:/login";
        }
        Optional<User> found = userService.findById(userId);
        if (!found.isPresent()) {
            return "redirect:/login"; // the account no longer exists
        }
        User user = found.get();

        // Sellers (and any role other than BUYER) can't buy: show the message on the page itself.
        if (!UserService.ROLE_BUYER.equals(user.getRole())) {
            model.addAttribute("sellerBlocked", true);
            return "checkout.jsp";
        }

        List<CartSellerGroup> groups = cartService.groupBySeller(session);
        if (groups.isEmpty()) {
            flash.addFlashAttribute("error", "سلتك فارغة. أضف منتجات قبل إتمام الشراء.");
            return "redirect:/cart";
        }
        if (cartService.hasProblems(groups)) {
            flash.addFlashAttribute("error", "بعض المنتجات في سلتك تحتاج إلى تعديل قبل إتمام الشراء.");
            return "redirect:/cart";
        }

        model.addAttribute("buyer", user);
        model.addAttribute("groups", groups);
        model.addAttribute("cartTotal", cartService.cartTotal(groups));
        model.addAttribute("step", 1); // which step the indicator highlights
        return "checkout.jsp";
    }
}
