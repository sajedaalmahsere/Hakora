package com.axsos.hakora.controller;

import java.security.Principal;
import java.util.List;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.axsos.hakora.dto.AddressForm;
import com.axsos.hakora.dto.ProfileForm;
import com.axsos.hakora.model.Address;
import com.axsos.hakora.model.Category;
import com.axsos.hakora.model.Order;
import com.axsos.hakora.model.OrderStatus;
import com.axsos.hakora.model.User;
import com.axsos.hakora.service.AddressService;
import com.axsos.hakora.service.CatalogService;
import com.axsos.hakora.service.OrderService;
import com.axsos.hakora.service.UserService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import com.axsos.hakora.dto.OrderLive;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;

/**
 * Buyer dashboard: overview, orders (+ details, cancel), addresses (CRUD) and profile.
 * Every method first loads the signed-in user from the database and checks the role:
 *   dashboard + profile -> BUYER only; orders + addresses -> BUYER or SELLER (a seller's own purchases).
 * Every order / address is loaded together with the buyer's id, so nobody can open someone else's.
 */
@Controller
public class BuyerController {

    private final UserService userService;
    private final OrderService orderService;
    private final AddressService addressService;
    private final CatalogService catalogService;

    public BuyerController(UserService userService, OrderService orderService,
                           AddressService addressService, CatalogService catalogService) {
        this.userService = userService;
        this.orderService = orderService;
        this.addressService = addressService;
        this.catalogService = catalogService;
    }

    /** Categories for the shared footer's «الفئات» column, added to every page of this controller. */
    @ModelAttribute("categories")
    public List<Category> categories() {
        return catalogService.getCategories();
    }

    /** The signed-in buyer, or null (not signed in, or not a buyer). */
    private User currentBuyer(Principal principal) {
        if (principal == null) {
            return null;
        }
        return userService.getBuyer(principal.getName()); // principal.getName() is the email
    }

    /**
     * The signed-in shopper for my orders and my addresses: a buyer, or a seller (sellers buy from
     * other sellers too), or null. The dashboard and profile stay buyer-only (currentBuyer).
     */
    private User currentShopper(Principal principal) {
        if (principal == null) {
            return null;
        }
        return userService.getShopper(principal.getName()); // principal.getName() is the email
    }

    /** Where to send someone who may not see buyer pages. */
    private String notBuyer() {
        return "redirect:/"; // only a second safety net: SecurityConfig already sends signed-out users to /login and shows the 403 page to the other role
    }

    /* ======================= Overview ======================= */

    @GetMapping("/buyer/dashboard")
    public String dashboard(Principal principal, Model model) {
        User buyer = currentBuyer(principal);
        if (buyer == null) {
            return notBuyer();
        }
        List<Order> orders = orderService.getBuyerOrders(buyer.getId()); // newest first
        List<Address> addresses = addressService.getAddresses(buyer.getId());

        model.addAttribute("buyer", buyer);
        model.addAttribute("latestOrders", orders.size() > 3 ? orders.subList(0, 3) : orders); // «أحدث الطلبات»
        // The address card shows the buyer's first saved address (null = empty state).
        // TODO: "default address" (addresses.is_default) – not part of this task, so the first address is shown.
        model.addAttribute("firstAddress", addresses.isEmpty() ? null : addresses.get(0));
        model.addAttribute("buyerTab", "overview");
        return "buyer-dashboard.jsp";
    }

    /* ======================= Orders ======================= */

    @GetMapping("/buyer/orders")
    public String orders(@RequestParam(value = "status", required = false) String status,
                         Principal principal, Model model) {
        User buyer = currentShopper(principal);
        if (buyer == null) {
            return notBuyer();
        }
        OrderStatus selected = orderService.parseStatus(status); // null = «كل الحالات»
        List<Order> orders = orderService.getBuyerOrders(buyer.getId()); // only this buyer's, newest first

        model.addAttribute("buyer", buyer);
        model.addAttribute("orders", orderService.filterByStatus(orders, selected));
        model.addAttribute("statuses", new OrderStatus[] { OrderStatus.PREPARING, OrderStatus.READY,
                OrderStatus.OUT_FOR_DELIVERY, OrderStatus.DELIVERED, OrderStatus.PICKED_UP, OrderStatus.CANCELLED });
        model.addAttribute("selectedStatus", selected == null ? "" : selected.name());
        model.addAttribute("hasOrders", !orders.isEmpty());
        model.addAttribute("buyerTab", "orders");
        return "buyer-orders.jsp";
    }

    @GetMapping("/buyer/orders/{id}")
    public String orderDetails(@PathVariable("id") Long id, Principal principal, Model model) {
        User buyer = currentShopper(principal);
        if (buyer == null) {
            return notBuyer();
        }
        Order order = orderService.getBuyerOrder(id, buyer.getId());
        if (order == null) {
            return "redirect:/buyer/orders"; // not found, or not this buyer's order
        }
        model.addAttribute("buyer", buyer);
        model.addAttribute("order", order);
        model.addAttribute("steps", orderService.getBuyerTimeline(order));
        model.addAttribute("buyerTab", "orders");
        return "buyer-order.jsp";
    }

        /**
     * AJAX: the current status of some of this buyer's orders, e.g. GET /buyer/orders/live?ids=5,6,7
     * order-live.js asks for it every few seconds, so the page shows the seller's changes without a refresh.
     * It returns JSON, not a page.
     */
    @GetMapping("/buyer/orders/live")
    public ResponseEntity<List<OrderLive>> liveOrders(@RequestParam("ids") List<Long> ids, Principal principal) {
        User buyer = currentShopper(principal);
        if (buyer == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        return ResponseEntity.ok(orderService.getLiveOrders(buyer.getId(), ids));
    }

    @PostMapping("/buyer/orders/{id}/cancel")
    public String cancelOrder(@PathVariable("id") Long id, Principal principal, RedirectAttributes flash) {
        User buyer = currentShopper(principal);
        if (buyer == null) {
            return notBuyer();
        }
        if (orderService.getBuyerOrder(id, buyer.getId()) == null) {
            return "redirect:/buyer/orders"; // not found, or another buyer's order: change nothing
        }
        String error = orderService.cancelByBuyer(id, buyer.getId()); // checks owner + PENDING again
        if (error == null) {
            flash.addFlashAttribute("success", "تم إلغاء الطلب #" + id + ".");
        } else {
            flash.addFlashAttribute("error", error);
        }
        return "redirect:/buyer/orders/" + id;
    }

    /* ======================= Addresses ======================= */

    @GetMapping("/buyer/addresses")
    public String addresses(Principal principal, Model model) {
        User buyer = currentShopper(principal);
        if (buyer == null) {
            return notBuyer();
        }
        model.addAttribute("buyer", buyer);
        model.addAttribute("addresses", addressService.getAddresses(buyer.getId()));
        model.addAttribute("buyerTab", "addresses");
        return "buyer-addresses.jsp";
    }

    @GetMapping("/buyer/addresses/new")
    public String newAddress(Principal principal, Model model) {
        User buyer = currentShopper(principal);
        if (buyer == null) {
            return notBuyer();
        }
        AddressForm form = new AddressForm();
        // No city chosen yet: the list starts with «اختر المدينة».
        return showAddressForm(buyer, form, null, model);
    }

    @PostMapping("/buyer/addresses")
    public String createAddress(@Valid @ModelAttribute("addressForm") AddressForm form, BindingResult result,
                                Principal principal, Model model, RedirectAttributes flash) {
        User buyer = currentShopper(principal);
        if (buyer == null) {
            return notBuyer();
        }
        if (!result.hasFieldErrors("city") && !addressService.isKnownCity(form.getCity())) {
            result.rejectValue("city", "unknown", "اختر المدينة.");
        }
        if (result.hasErrors()) {
            return showAddressForm(buyer, form, null, model);
        }
        addressService.create(form, buyer);
        flash.addFlashAttribute("success", "تمت إضافة العنوان.");
        return "redirect:/buyer/addresses";
    }

    @GetMapping("/buyer/addresses/{id}/edit")
    public String editAddress(@PathVariable("id") Long id, Principal principal, Model model) {
        User buyer = currentShopper(principal);
        if (buyer == null) {
            return notBuyer();
        }
        Address address = addressService.getAddress(id, buyer.getId());
        if (address == null) {
            return "redirect:/buyer/addresses";
        }
        return showAddressForm(buyer, addressService.toForm(address), id, model);
    }

    @PostMapping("/buyer/addresses/{id}")
    public String updateAddress(@PathVariable("id") Long id,
                                @Valid @ModelAttribute("addressForm") AddressForm form, BindingResult result,
                                Principal principal, Model model, RedirectAttributes flash) {
        User buyer = currentShopper(principal);
        if (buyer == null) {
            return notBuyer();
        }
        if (addressService.getAddress(id, buyer.getId()) == null) {
            return "redirect:/buyer/addresses";
        }
        if (!result.hasFieldErrors("city") && !addressService.isKnownCity(form.getCity())) {
            result.rejectValue("city", "unknown", "اختر المدينة.");
        }
        if (result.hasErrors()) {
            return showAddressForm(buyer, form, id, model);
        }
        addressService.update(id, form, buyer.getId());
        flash.addFlashAttribute("success", "تم حفظ تعديلات العنوان.");
        return "redirect:/buyer/addresses";
    }

    @PostMapping("/buyer/addresses/{id}/delete")
    public String deleteAddress(@PathVariable("id") Long id, Principal principal, RedirectAttributes flash) {
        User buyer = currentShopper(principal);
        if (buyer == null) {
            return notBuyer();
        }
        if (addressService.delete(id, buyer.getId())) {
            flash.addFlashAttribute("success", "تم حذف العنوان.");
        }
        return "redirect:/buyer/addresses";
    }

    /** addressId = null for a new address. */
    private String showAddressForm(User buyer, AddressForm form, Long addressId, Model model) {
        model.addAttribute("buyer", buyer);
        model.addAttribute("addressForm", form);
        model.addAttribute("addressId", addressId);
        model.addAttribute("cities", AddressService.CITIES);
        model.addAttribute("buyerTab", "addresses");
        return "buyer-address-form.jsp";
    }

    /* ======================= Profile ======================= */

    @GetMapping("/buyer/profile")
    public String profile(Principal principal, Model model) {
        User buyer = currentBuyer(principal);
        if (buyer == null) {
            return notBuyer();
        }
        ProfileForm form = new ProfileForm();
        form.setFullName(buyer.getFullName());
        form.setPhone(buyer.getPhone());
        model.addAttribute("buyer", buyer);
        model.addAttribute("profileForm", form);
        model.addAttribute("buyerTab", "profile");
        return "buyer-profile.jsp";
    }

    @PostMapping("/buyer/profile")
    public String updateProfile(@Valid @ModelAttribute("profileForm") ProfileForm form, BindingResult result,
                                Principal principal, HttpSession session, Model model, RedirectAttributes flash) {
        User buyer = currentBuyer(principal);
        if (buyer == null) {
            return notBuyer();
        }
        if (!result.hasFieldErrors("phone") && !userService.isValidPhone(form.getPhone())) {
            result.rejectValue("phone", "invalid", "أدخل رقم هاتف صحيحاً، مثل 0599123456.");
        }
        if (result.hasErrors()) {
            model.addAttribute("buyer", buyer);
            model.addAttribute("buyerTab", "profile");
            return "buyer-profile.jsp";
        }
        User saved = userService.updateProfile(buyer.getId(), form);
        session.setAttribute("userName", saved.getFullName()); // navbar shows the new name
        flash.addFlashAttribute("success", "تم حفظ بيانات حسابك.");
        return "redirect:/buyer/profile";
    }
}
