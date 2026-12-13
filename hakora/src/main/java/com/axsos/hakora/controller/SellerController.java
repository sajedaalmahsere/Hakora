package com.axsos.hakora.controller;

import java.io.IOException;
import java.security.Principal;
import java.time.LocalDate;
import java.util.List;

import org.springframework.core.io.Resource;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.axsos.hakora.dto.ProductForm;
import com.axsos.hakora.dto.ProfileForm;
import com.axsos.hakora.dto.StoreForm;
import com.axsos.hakora.model.Category;
import com.axsos.hakora.model.Order;
import com.axsos.hakora.model.Product;
import com.axsos.hakora.model.SellerProfile;
import com.axsos.hakora.model.User;
import com.axsos.hakora.service.AddressService;
import com.axsos.hakora.service.CatalogService;
import com.axsos.hakora.service.CertificateService;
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
    private final CertificateService certificateService;

    public SellerController(UserService userService, SellerService sellerService,
                            OrderService orderService, CatalogService catalogService,
                            ImageStorageService imageStorage, CertificateService certificateService) {
        this.userService = userService;
        this.sellerService = sellerService;
        this.orderService = orderService;
        this.catalogService = catalogService;
        this.imageStorage = imageStorage;
        this.certificateService = certificateService;
    }

    /** Categories for the footer and for the product form's category list. */
    @ModelAttribute("categories")
    public List<Category> categories() {
        return catalogService.getCategories();
    }

    /** The number on the «الطلبات» badge in the side menu (new orders waiting for the seller). */
    @ModelAttribute("newOrderCount")
    public long newOrderCount(Principal principal) {
        User seller = currentSeller(principal);
        return seller == null ? 0 : orderService.countPending(seller.getSellerProfile().getId());
    }

    /** The signed-in seller, or null (not signed in, or not a seller). */
    private User currentSeller(Principal principal) {
        if (principal == null) {
            return null;
        }
        return userService.getSeller(principal.getName()); // principal.getName() is the email
    }

    /** Where to send someone who may not see seller pages. */
    private String notSeller() {
        return "redirect:/"; // only a second safety net: SecurityConfig already sends signed-out users to /login and shows the 403 page to the other role
    }

    private <T> List<T> firstThree(List<T> list) {
        return list.size() > 3 ? list.subList(0, 3) : list;
    }

    /* ======================= Overview ======================= */

    @GetMapping("/seller/dashboard")
    public String dashboard(Principal principal, Model model) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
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
                           Principal principal, Model model) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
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
    public String toggleProduct(@PathVariable("id") Long id, Principal principal, RedirectAttributes flash) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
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
    public String deleteProduct(@PathVariable("id") Long id, Principal principal, RedirectAttributes flash) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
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
    public String newProduct(Principal principal, Model model) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
        }
        return showProductForm(seller, new ProductForm(), null, null, model);
    }

    /**
     * The form is sent as multipart/form-data, so Spring fills form.imageFile with the chosen file.
     * Order: check everything -> save the image file -> save the product with the image's address.
     */
    @PostMapping("/seller/products")
    public String createProduct(@Valid @ModelAttribute("productForm") ProductForm form, BindingResult result,
                                Principal principal, Model model, RedirectAttributes flash) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
        }
        checkProductForm(form, result);
        // A home producer needs a valid health certificate to publish (a new one can be uploaded right here).
        boolean newCertificate = false;
        if (certificateService.isHomeProducer(seller.getSellerProfile())) {
            newCertificate = checkCertificate(seller.getSellerProfile(), form.getCertificateFile(), form.getCertificateExpiry(), result);
        }
        if (result.hasErrors()) {
            return showProductForm(seller, form, null, null, model);
        }
        if (newCertificate && !saveNewCertificate(seller, form.getCertificateFile(), form.getCertificateExpiry(), result)) {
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
    public String editProduct(@PathVariable("id") Long id, Principal principal, Model model) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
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
                                Principal principal, Model model, RedirectAttributes flash) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
        }
        Long sellerId = seller.getSellerProfile().getId();
        Product product = sellerService.getProduct(id, sellerId);
        if (product == null) {
            return "redirect:/seller/products";
        }
        // The current image comes from the database, never from the browser.
        String oldImageUrl = product.getImageUrl();

        checkProductForm(form, result);
        // A home producer needs a valid health certificate to edit products too.
        boolean newCertificate = false;
        if (certificateService.isHomeProducer(seller.getSellerProfile())) {
            newCertificate = checkCertificate(seller.getSellerProfile(), form.getCertificateFile(), form.getCertificateExpiry(), result);
        }
        if (result.hasErrors()) {
            return showProductForm(seller, form, id, oldImageUrl, model);
        }
        if (newCertificate && !saveNewCertificate(seller, form.getCertificateFile(), form.getCertificateExpiry(), result)) {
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
        // Health certificate box: only for home producers
        model.addAttribute("certificateRequired", certificateService.isHomeProducer(seller.getSellerProfile()));
        model.addAttribute("chooseCertificateAgain", !certificateService.isEmpty(form.getCertificateFile()));
        addCertificateInfo(seller.getSellerProfile(), model);
        return "seller-product-form.jsp";
    }

    /* ======================= Health certificate (home producers) ======================= */

    /**
     * The health certificate is REQUIRED for a home producer (store form and product form).
     * OK when a new file + a future expiry date was sent, or when the saved certificate is still valid.
     * The errors go on the fields "certificateFile" / "certificateExpiry" (both forms have them).
     *
     * @return true when a new file was sent (save it with saveNewCertificate after all checks pass)
     */
    private boolean checkCertificate(SellerProfile store, MultipartFile file, LocalDate expiry, BindingResult result) {
        if (!certificateService.isEmpty(file)) {
            String fileError = certificateService.validate(file);
            if (fileError != null) {
                result.rejectValue("certificateFile", "invalid", fileError);
            }
            if (expiry == null) {
                result.rejectValue("certificateExpiry", "required", "اكتب تاريخ انتهاء الشهادة.");
            } else if (expiry.isBefore(LocalDate.now())) {
                result.rejectValue("certificateExpiry", "past", "تاريخ الانتهاء يجب أن يكون في المستقبل.");
            }
            return true;
        }
        // No new file: the saved certificate must exist, have a date, and not be expired.
        if (store.getHealthCertificatePath() == null || store.getHealthCertificateExpiry() == null) {
            result.rejectValue("certificateFile", "required", "الشهادة الصحية إجبارية للمنتج المنزلي. ارفع ملف الشهادة مع تاريخ انتهائها.");
        } else if (store.getHealthCertificateExpiry().isBefore(LocalDate.now())) {
            result.rejectValue("certificateFile", "expired", "شهادتك الصحية منتهية. يرجى رفع شهادة جديدة.");
        }
        return false;
    }

    /**
     * Product form: 1. save the new file, 2. save it on the store, 3. only then delete the old file.
     *
     * @return false when the file could not be saved (an error is added to the form)
     */
    private boolean saveNewCertificate(User seller, MultipartFile file, LocalDate expiry, BindingResult result) {
        String newName;
        try {
            newName = certificateService.save(file);
        } catch (IOException e) {
            result.rejectValue("certificateFile", "save", "تعذّر حفظ الملف. حاول مرة أخرى.");
            return false;
        }
        String oldName;
        try {
            oldName = sellerService.replaceCertificate(seller.getId(), newName, expiry);
        } catch (RuntimeException e) {
            certificateService.delete(newName); // the database was not saved: don't keep the new file
            throw e;
        }
        certificateService.delete(oldName);
        return true;
    }

    /** The saved certificate for the box (store page and product page). Nothing is added when there is none. */
    private void addCertificateInfo(SellerProfile store, Model model) {
        String savedName = store.getHealthCertificatePath();
        if (savedName == null) {
            return;
        }
        String status = certificateService.statusOf(savedName, store.getHealthCertificateExpiry());
        model.addAttribute("certificateType", certificateService.typeOf(savedName));
        model.addAttribute("certificateStatus", status);
        model.addAttribute("savedCertificateExpiry", store.getHealthCertificateExpiry());
        // Usable = can publish with it: it has a date and is not expired
        boolean usable = store.getHealthCertificateExpiry() != null && !status.equals(CertificateService.EXPIRED);
        model.addAttribute("certificateUsable", usable);
        if (store.getHealthCertificateUploadedAt() != null) {
            model.addAttribute("certificateUploadedAt", store.getHealthCertificateUploadedAt().toLocalDate());
        }
    }

    /* ======================= Orders ======================= */

    @GetMapping("/seller/orders")
    public String orders(@RequestParam(value = "filter", defaultValue = "new") String filter,
                         Principal principal, Model model) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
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
    public String orderDetails(@PathVariable("id") Long id, Principal principal, Model model) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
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
                               Principal principal, RedirectAttributes flash) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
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
    public String store(Principal principal, Model model) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
        }
        return showStoreForm(seller, sellerService.toStoreForm(seller.getSellerProfile()), model);
    }

    @PostMapping("/seller/store")
    public String updateStore(@Valid @ModelAttribute("storeForm") StoreForm form, BindingResult result,
                            Principal principal, Model model, RedirectAttributes flash) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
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

        // Health certificate: REQUIRED for «منتج منزلي». A file sent with «مزارع» is ignored.
        boolean newCertificate = false;
        if ("HOME_PRODUCER".equals(form.getSellerType())) {
            newCertificate = checkCertificate(seller.getSellerProfile(), form.getCertificateFile(), form.getCertificateExpiry(), result);
        }

        if (result.hasErrors()) {
            return showStoreForm(seller, form, model);
        }

        // 1. save the new file, 2. save the database, 3. only then delete the old file
        String newCertificateName = null;
        if (newCertificate) {
            try {
                newCertificateName = certificateService.save(form.getCertificateFile());
            } catch (IOException e) {
                result.rejectValue("certificateFile", "save", "تعذّر حفظ الملف. حاول مرة أخرى.");
                return showStoreForm(seller, form, model);
            }
        }
        String oldCertificateName;
        try {
            oldCertificateName = sellerService.updateStore(seller.getId(), form, newCertificateName);
        } catch (RuntimeException e) {
            certificateService.delete(newCertificateName); // the database was not saved: don't keep the new file
            throw e;
        }
        certificateService.delete(oldCertificateName);

        flash.addFlashAttribute("success", "تم حفظ ملف المتجر.");
        return "redirect:/seller/store";
    }

    /** Opens the seller's OWN health certificate (the URL has no id, so nobody can open another seller's). */
    @GetMapping("/seller/store/certificate")
    public ResponseEntity<Resource> storeCertificate(Principal principal) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
        }
        return certificateService.fileResponse(seller.getSellerProfile());
    }

    private String showStoreForm(User seller, StoreForm form, Model model) {
        model.addAttribute("seller", seller);
        model.addAttribute("storeForm", form);
        model.addAttribute("cities", AddressService.CITIES);
        model.addAttribute("sellerTab", "store");

        // The saved certificate (the box is shown only while «منتج منزلي» is chosen).
        // The browser cannot keep a chosen file after an error, so ask for it again.
        model.addAttribute("chooseCertificateAgain", !certificateService.isEmpty(form.getCertificateFile()));
        addCertificateInfo(seller.getSellerProfile(), model);
        return "seller-store.jsp";
    }

    /* ======================= Personal profile ======================= */

    @GetMapping("/seller/profile")
    public String profile(Principal principal, Model model) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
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
                                Principal principal, HttpSession session, Model model, RedirectAttributes flash) {
        User seller = currentSeller(principal);
        if (seller == null) {
            return notSeller();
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
