package com.axsos.hakora.controller;

import java.io.IOException;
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

import com.axsos.hakora.dto.ProductForm;
import com.axsos.hakora.dto.ProfileForm;
import com.axsos.hakora.dto.StoreForm;
import com.axsos.hakora.model.Category;
import com.axsos.hakora.model.Order;
import com.axsos.hakora.model.Product;
import com.axsos.hakora.model.User;
import com.axsos.hakora.service.AddressService;
import com.axsos.hakora.service.CatalogService;
import com.axsos.hakora.service.ImageStorageService;
import com.axsos.hakora.service.OrderService;
import com.axsos.hakora.service.SellerService;
import com.axsos.hakora.service.UserService;

import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;

/**
 * Seller dashboard: overview, products (+ add / edit / hide / delete), orders (+ details, status changes),
 * store profile and personal profile.
 * Every method first loads the signed-in user from the database and checks the SELLER role.
 * Every product / order is loaded together with the seller's id, so nobody can open someone else's.
 */
@Controller
public class SellerController {

    private final UserService userService;
    private final SellerService sellerService;
    private final OrderService orderService;
    private final CatalogService catalogService;
    private final ImageStorageService imageStorage;

    public SellerController(UserService userService, SellerService sellerService,
                            OrderService orderService, CatalogService catalogService,
                            ImageStorageService imageStorage) {
        this.userService = userService;
        this.sellerService = sellerService;
        this.orderService = orderService;
        this.catalogService = catalogService;
        this.imageStorage = imageStorage;
    }

    /** Categories for the footer and for the product form's category list. */
    @ModelAttribute("categories")
    public List<Category> categories() {
        return catalogService.getCategories();
    }

    /** The number on the «الطلبات» badge in the side menu (new orders waiting for the seller). */
    @ModelAttribute("newOrderCount")
    public long newOrderCount(HttpSession session) {
        User seller = currentSeller(session);
        return seller == null ? 0 : orderService.countPending(seller.getSellerProfile().getId());
    }

    /** The signed-in seller, or null (not signed in, or not a seller). */
    private User currentSeller(HttpSession session) {
        Long userId = (Long) session.getAttribute("userId");
        if (userId == null) {
            return null;
        }
        return userService.getSeller(userId);
    }

    /** Where to send someone who may not see seller pages. */
    private String notSeller(HttpSession session) {
        if (session.getAttribute("userId") == null) {
            return "redirect:/login";
        }
        return "redirect:/"; // signed in, but a buyer
    }

    private <T> List<T> firstThree(List<T> list) {
        return list.size() > 3 ? list.subList(0, 3) : list;
    }

    /* ======================= Overview ======================= */

    @GetMapping("/seller/dashboard")
    public String dashboard(HttpSession session, Model model) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        Long sellerId = seller.getSellerProfile().getId();
        List<Product> products = sellerService.getProducts(sellerId);
        List<Order> orders = orderService.getSellerOrders(sellerId);

        model.addAttribute("seller", seller);
        model.addAttribute("productCount", products.size());
        model.addAttribute("activeCount", sellerService.countByStatus(products, "active"));
        model.addAttribute("outCount", sellerService.countByStatus(products, "out"));
        model.addAttribute("progressCount", orderService.countForSeller(orders, "progress"));
        model.addAttribute("doneCount", orderService.countForSeller(orders, "done"));
        model.addAttribute("latestOrders", firstThree(orders));
        model.addAttribute("latestProducts", firstThree(products));
        model.addAttribute("sellerTab", "overview");
        return "seller-dashboard.jsp";
    }

    /* ======================= Products ======================= */

    @GetMapping("/seller/products")
    public String products(@RequestParam(value = "q", defaultValue = "") String q,
                           @RequestParam(value = "status", defaultValue = "all") String status,
                           @RequestParam(value = "category", required = false) Long category,
                           HttpSession session, Model model) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        if (!status.equals("active") && !status.equals("low") && !status.equals("out") && !status.equals("hidden")) {
            status = "all";
        }
        List<Product> all = sellerService.getProducts(seller.getSellerProfile().getId());

        model.addAttribute("seller", seller);
        model.addAttribute("products", sellerService.filterProducts(all, q, status, category));
        model.addAttribute("totalCount", all.size());
        model.addAttribute("activeCount", sellerService.countByStatus(all, "active"));
        model.addAttribute("q", q);
        model.addAttribute("status", status);
        model.addAttribute("selectedCategory", category);
        model.addAttribute("sellerTab", "products");
        return "seller-products.jsp";
    }

    @PostMapping("/seller/products/{id}/toggle")
    public String toggleProduct(@PathVariable("id") Long id, HttpSession session, RedirectAttributes flash) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        Product product = sellerService.toggleAvailability(id, seller.getSellerProfile().getId());
        if (product != null) {
            flash.addFlashAttribute("success", product.isAvailability()
                    ? "أصبح «" + product.getName() + "» ظاهراً في المتجر."
                    : "تم إخفاء «" + product.getName() + "» من المتجر.");
        }
        return "redirect:/seller/products";
    }

    @PostMapping("/seller/products/{id}/delete")
    public String deleteProduct(@PathVariable("id") Long id, HttpSession session, RedirectAttributes flash) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        Long sellerId = seller.getSellerProfile().getId();
        Product product = sellerService.getProduct(id, sellerId);
        String imageUrl = product == null ? null : product.getImageUrl();

        String error = sellerService.delete(id, sellerId);
        if (error == null) {
            imageStorage.delete(imageUrl); // the product is gone, so its image file can go too
            flash.addFlashAttribute("success", "تم حذف المنتج.");
        } else {
            flash.addFlashAttribute("error", error);
        }
        return "redirect:/seller/products";
    }

    @GetMapping("/seller/products/new")
    public String newProduct(HttpSession session, Model model) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        return showProductForm(seller, new ProductForm(), null, null, model);
    }

    /**
     * The form is sent as multipart/form-data, so Spring fills form.imageFile with the chosen file.
     * Order: check everything -> save the image file -> save the product with the image's address.
     */
    @PostMapping("/seller/products")
    public String createProduct(@Valid @ModelAttribute("productForm") ProductForm form, BindingResult result,
                                HttpSession session, Model model, RedirectAttributes flash) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        checkProductForm(form, result);
        if (result.hasErrors()) {
            return showProductForm(seller, form, null, null, model);
        }

        String imageUrl;
        try {
            imageUrl = imageStorage.save(form.getImageFile()); // null when no image was chosen
        } catch (IOException e) {
            result.rejectValue("imageFile", "save", "تعذّر حفظ الصورة، حاول مرة أخرى.");
            return showProductForm(seller, form, null, null, model);
        }

        sellerService.create(form, seller.getSellerProfile(), imageUrl);
        flash.addFlashAttribute("success", "تم نشر «" + form.getName() + "» في متجرك.");
        return "redirect:/seller/products";
    }

    @GetMapping("/seller/products/{id}/edit")
    public String editProduct(@PathVariable("id") Long id, HttpSession session, Model model) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        Product product = sellerService.getProduct(id, seller.getSellerProfile().getId());
        if (product == null) {
            return "redirect:/seller/products";
        }
        return showProductForm(seller, sellerService.toForm(product), id, product.getImageUrl(), model);
    }

    @PostMapping("/seller/products/{id}")
    public String updateProduct(@PathVariable("id") Long id,
                                @Valid @ModelAttribute("productForm") ProductForm form, BindingResult result,
                                HttpSession session, Model model, RedirectAttributes flash) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        Long sellerId = seller.getSellerProfile().getId();
        Product product = sellerService.getProduct(id, sellerId);
        if (product == null) {
            return "redirect:/seller/products";
        }
        // The current image comes from the database, never from the browser.
        String oldImageUrl = product.getImageUrl();

        checkProductForm(form, result);
        if (result.hasErrors()) {
            return showProductForm(seller, form, id, oldImageUrl, model);
        }

        // Decide the product's image after this edit.
        String newImageUrl = oldImageUrl;                  // 1. nothing changed: keep the old image
        if (!imageStorage.isEmpty(form.getImageFile())) {  // 2. a new file was chosen: save it
            try {
                newImageUrl = imageStorage.save(form.getImageFile());
            } catch (IOException e) {
                result.rejectValue("imageFile", "save", "تعذّر حفظ الصورة، حاول مرة أخرى.");
                return showProductForm(seller, form, id, oldImageUrl, model);
            }
        } else if (form.isRemoveImage()) {                 // 3. "remove image" was clicked
            newImageUrl = null;
        }

        sellerService.update(id, form, sellerId, newImageUrl);

        // The old file is not used anymore (replaced or removed): delete it from the disk.
        if (oldImageUrl != null && !oldImageUrl.equals(newImageUrl)) {
            imageStorage.delete(oldImageUrl);
        }
        flash.addFlashAttribute("success", "تم حفظ تعديلات «" + form.getName() + "».");
        return "redirect:/seller/products";
    }

    /** Checks that the annotations on ProductForm can't express. */
    private void checkProductForm(ProductForm form, BindingResult result) {
        if (!result.hasFieldErrors("categoryId") && !sellerService.isKnownCategory(form.getCategoryId())) {
            result.rejectValue("categoryId", "unknown", "اختر فئة من القائمة.");
        }
        if (!result.hasFieldErrors("unit") && !sellerService.isKnownUnit(form.getUnit())) {
            result.rejectValue("unit", "unknown", "اختر وحدة من القائمة.");
        }
        // Check the uploaded image on the server: size and real file type.
        String imageError = imageStorage.validate(form.getImageFile());
        if (imageError != null) {
            result.rejectValue("imageFile", "invalid", imageError);
        }
    }

    /**
     * productId = null for a new product.
     * currentImageUrl = the image saved in the database (edit page), or null.
     */
    private String showProductForm(User seller, ProductForm form, Long productId, String currentImageUrl, Model model) {
        model.addAttribute("seller", seller);
        model.addAttribute("productForm", form);
        model.addAttribute("productId", productId);
        model.addAttribute("currentImageUrl", currentImageUrl);
        // Browsers cannot keep a chosen file after the page reloads, so ask the seller to choose it again.
        model.addAttribute("chooseImageAgain", !imageStorage.isEmpty(form.getImageFile()));
        model.addAttribute("units", SellerService.UNITS);
        model.addAttribute("sellerTab", productId == null ? "new" : "products");
        return "seller-product-form.jsp";
    }

    /* ======================= Orders ======================= */

    @GetMapping("/seller/orders")
    public String orders(@RequestParam(value = "filter", defaultValue = "new") String filter,
                         HttpSession session, Model model) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        if (!filter.equals("progress") && !filter.equals("done") && !filter.equals("closed") && !filter.equals("all")) {
            filter = "new";
        }
        List<Order> all = orderService.getSellerOrders(seller.getSellerProfile().getId());

        model.addAttribute("seller", seller);
        model.addAttribute("orders", orderService.filterForSeller(all, filter));
        model.addAttribute("filter", filter);
        model.addAttribute("totalCount", all.size());
        model.addAttribute("newCount", orderService.countForSeller(all, "new"));
        model.addAttribute("progressCount", orderService.countForSeller(all, "progress"));
        model.addAttribute("doneCount", orderService.countForSeller(all, "done"));
        model.addAttribute("closedCount", orderService.countForSeller(all, "closed"));
        model.addAttribute("sellerTab", "orders");
        return "seller-orders.jsp";
    }

    @GetMapping("/seller/orders/{id}")
    public String orderDetails(@PathVariable("id") Long id, HttpSession session, Model model) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        Order order = orderService.getSellerOrder(id, seller.getSellerProfile().getId());
        if (order == null) {
            return "redirect:/seller/orders"; // not found, or not this seller's order
        }
        model.addAttribute("seller", seller);
        model.addAttribute("order", order);
        model.addAttribute("steps", orderService.getTimeline(order));
        model.addAttribute("actions", orderService.getSellerActions(order));
        model.addAttribute("sellerTab", "orders");
        return "seller-order.jsp";
    }

    /** "from" = the status the seller saw on the page, "to" = the status chosen. */
    @PostMapping("/seller/orders/{id}/status")
    public String changeStatus(@PathVariable("id") Long id,
                               @RequestParam("from") String from, @RequestParam("to") String to,
                               HttpSession session, RedirectAttributes flash) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        String error = orderService.changeStatusBySeller(id, seller.getSellerProfile().getId(), from, to);
        if (error == null) {
            flash.addFlashAttribute("success", "تم تحديث حالة الطلب #" + id + ".");
        } else {
            flash.addFlashAttribute("error", error);
        }
        return "redirect:/seller/orders/" + id;
    }

    /* ======================= Store profile ======================= */

    @GetMapping("/seller/store")
    public String store(HttpSession session, Model model) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        return showStoreForm(seller, sellerService.toStoreForm(seller.getSellerProfile()), model);
    }

    @PostMapping("/seller/store")
    public String updateStore(@Valid @ModelAttribute("storeForm") StoreForm form, BindingResult result,
                            HttpSession session, Model model, RedirectAttributes flash) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        if (!result.hasFieldErrors("sellerType") && !sellerService.isKnownSellerType(form.getSellerType())) {
            result.rejectValue("sellerType", "unknown", "اختر نوع البائع.");
        }
        if (!result.hasFieldErrors("city") && !AddressService.CITIES.contains(form.getCity())) {
            result.rejectValue("city", "unknown", "اختر مدينة من القائمة.");
        }
        if (!form.isOffersDelivery() && !form.isOffersPickup()) {
            result.rejectValue("offersPickup", "required", "اختر طريقة واحدة على الأقل: التوصيل أو الاستلام.");
        }
        if (result.hasErrors()) {
            return showStoreForm(seller, form, model);
        }
        sellerService.updateStore(seller.getId(), form);
        flash.addFlashAttribute("success", "تم حفظ ملف المتجر.");
        return "redirect:/seller/store";
    }

    private String showStoreForm(User seller, StoreForm form, Model model) {
        model.addAttribute("seller", seller);
        model.addAttribute("storeForm", form);
        model.addAttribute("cities", AddressService.CITIES);
        model.addAttribute("sellerTab", "store");
        return "seller-store.jsp";
    }

    /* ======================= Personal profile ======================= */

    @GetMapping("/seller/profile")
    public String profile(HttpSession session, Model model) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        ProfileForm form = new ProfileForm();
        form.setFullName(seller.getFullName());
        form.setPhone(seller.getPhone());
        model.addAttribute("seller", seller);
        model.addAttribute("profileForm", form);
        model.addAttribute("sellerTab", "profile");
        return "seller-profile.jsp";
    }

    @PostMapping("/seller/profile")
    public String updateProfile(@Valid @ModelAttribute("profileForm") ProfileForm form, BindingResult result,
                                HttpSession session, Model model, RedirectAttributes flash) {
        User seller = currentSeller(session);
        if (seller == null) {
            return notSeller(session);
        }
        if (!result.hasFieldErrors("phone") && !userService.isValidPhone(form.getPhone())) {
            result.rejectValue("phone", "invalid", "أدخل رقم هاتف صحيحاً، مثل 0599123456.");
        }
        if (result.hasErrors()) {
            model.addAttribute("seller", seller);
            model.addAttribute("sellerTab", "profile");
            return "seller-profile.jsp";
        }
        User saved = userService.updateProfile(seller.getId(), form);
        session.setAttribute("userName", saved.getFullName()); // navbar shows the new name
        flash.addFlashAttribute("success", "تم حفظ بياناتك.");
        return "redirect:/seller/profile";
    }
}