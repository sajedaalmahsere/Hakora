package com.axsos.hakora.controller;

import java.security.Principal;
import java.util.List;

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
import com.axsos.hakora.service.UserService;

import jakarta.servlet.http.HttpSession;

/**
 * The shopping cart page (WEB-INF/cart.jsp) and its three actions: add, update quantity, remove.
 *
 * Buyers and sellers can use the cart (a seller buys from OTHER sellers). Every method loads the signed-in user
 * from the database and checks the role (the session only holds the user id). All POST methods end with a redirect
 * ("Post/Redirect/Get"), so refreshing the page never sends the form twice.
 */
@Controller
public class CartController {

    private final UserService userService;
    private final CartService cartService;
    private final CatalogService catalogService;

    public CartController(UserService userService, CartService cartService, CatalogService catalogService) {
        this.userService = userService;
        this.cartService = cartService;
        this.catalogService = catalogService;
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

    /** Where to send someone who may not use the cart. */
    private String notBuyer() {
        return "redirect:/"; // only a second safety net: SecurityConfig already sends signed-out users to /login and shows the 403 page to the other role
    }

    /** "3" -> 3. Anything that is not a whole number -> null. */
    private Integer parseQuantity(String text) {
        if (text == null) {
            return null;
        }
        try {
            return Integer.parseInt(text.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    /* ======================= Cart page ======================= */

    @GetMapping("/cart")
    public String cart(Principal principal, HttpSession session, Model model) {
        User buyer = currentBuyer(principal);
        if (buyer == null) {
            return notBuyer();
        }
        List<CartSellerGroup> groups = cartService.groupBySeller(session);
        model.addAttribute("buyer", buyer);
        model.addAttribute("groups", groups);
        model.addAttribute("cartTotal", cartService.cartTotal(groups));
        model.addAttribute("hasProblems", cartService.hasProblems(groups));
        model.addAttribute("pieceCount", cartService.pieceCount(groups)); // «N قطعة من M بائعين»
        model.addAttribute("checkoutStep", 1);                           // stepper: ١ السلة
        return "cart.jsp";
    }

    /* ======================= Actions ======================= */

    /**
     * From the product card and the product details page (fields: productId, quantity).
     * Success -> the cart page. Problem -> back to the product page with the message.
     */
    @PostMapping("/cart/add")
    public String add(@RequestParam("productId") Long productId,
                      @RequestParam(value = "quantity", defaultValue = "1") String quantity,
                      Principal principal, HttpSession session, RedirectAttributes flash) {
        User shopper = currentBuyer(principal);
        if (shopper == null) {
            return notBuyer();
        }
        Integer qty = parseQuantity(quantity);
        // addItem also refuses a seller's own product (checked here on the server, not only hidden in the page)
        String error = qty == null ? "أدخل كمية صحيحة." : cartService.addItem(session, productId, qty, shopper);
        if (error != null) {
            flash.addFlashAttribute("error", error);
            // Back to the product page – unless the product can't be shown (deleted / hidden): that page
            // would redirect again and the message would be lost, so show it on the cart page instead.
            if (catalogService.getListedProduct(productId) != null) {
                return "redirect:/products/" + productId;
            }
            return "redirect:/cart";
        }
        flash.addFlashAttribute("success", "تمت إضافة المنتج إلى السلة.");
        return "redirect:/cart";
    }

    @PostMapping("/cart/update")
    public String update(@RequestParam("productId") Long productId,
                         @RequestParam("quantity") String quantity,
                         Principal principal, HttpSession session, RedirectAttributes flash) {
        if (currentBuyer(principal) == null) {
            return notBuyer();
        }
        Integer qty = parseQuantity(quantity);
        String error = qty == null ? "أدخل كمية صحيحة." : cartService.updateQuantity(session, productId, qty);
        if (error != null) {
            flash.addFlashAttribute("error", error);
        } else {
            flash.addFlashAttribute("success", "تم تحديث الكمية.");
        }
        return "redirect:/cart";
    }

    @PostMapping("/cart/remove")
    public String remove(@RequestParam("productId") Long productId,
                         Principal principal, HttpSession session, RedirectAttributes flash) {
        if (currentBuyer(principal) == null) {
            return notBuyer();
        }
        cartService.removeItem(session, productId);
        flash.addFlashAttribute("success", "تم حذف المنتج من السلة.");
        return "redirect:/cart";
    }
}
