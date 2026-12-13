package com.axsos.hakora.service;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDate;
import java.time.LocalDateTime;
import com.axsos.hakora.dto.ProductForm;
import com.axsos.hakora.dto.StoreForm;
import com.axsos.hakora.model.Product;
import com.axsos.hakora.model.SellerProfile;
import com.axsos.hakora.model.User;
import com.axsos.hakora.repository.CategoryRepository;
import com.axsos.hakora.repository.OrderRepository;
import com.axsos.hakora.repository.ProductRepository;
import com.axsos.hakora.repository.UserRepository;

/** Seller dashboard: the seller's products and store profile. (Orders are in OrderService.) */
@Service
public class SellerService {

    /** Units offered in the product form. */
    public static final List<String> UNITS = Arrays.asList("كغ", "مرطبان", "صندوق", "حبة", "لتر");

    public static final List<String> SELLER_TYPES = Arrays.asList("FARMER", "HOME_PRODUCER");

    private final ProductRepository productRepository;
    private final CategoryRepository categoryRepository;
    private final OrderRepository orderRepository;
    private final UserRepository userRepository;

    public SellerService(ProductRepository productRepository, CategoryRepository categoryRepository,
                         OrderRepository orderRepository, UserRepository userRepository) {
        this.productRepository = productRepository;
        this.categoryRepository = categoryRepository;
        this.orderRepository = orderRepository;
        this.userRepository = userRepository;
    }

    /* ======================= Checks ======================= */

    public boolean isKnownCategory(Long categoryId) {
        return categoryId != null && categoryRepository.existsById(categoryId);
    }

    public boolean isKnownUnit(String unit) {
        return UNITS.contains(unit);
    }

    public boolean isKnownSellerType(String type) {
        return SELLER_TYPES.contains(type);
    }

    /* ======================= Products ======================= */

   /** All products of this seller, newest first (archived ones count as deleted). */
    @Transactional(readOnly = true)
    public List<Product> getProducts(Long sellerId) {
        List<Product> result = new ArrayList<>();
        for (Product p : productRepository.findBySellerIdOrderByIdDesc(sellerId)) {
            if (!p.isArchived()) {
                result.add(p);
            }
        }
        return result;
    }

    /**
     * Search + filters for the "my products" page.
     *
     * @param status     all | active | low | out | hidden
     * @param categoryId null = every category
     */
    public List<Product> filterProducts(List<Product> products, String query, String status, Long categoryId) {
        String q = query == null ? "" : query.trim().toLowerCase();
        List<Product> result = new ArrayList<>();
        for (Product p : products) {
            boolean matchesQuery = q.isEmpty()
                    || (p.getName() != null && p.getName().toLowerCase().contains(q))
                    || (p.getDescription() != null && p.getDescription().toLowerCase().contains(q));
            boolean matchesCategory = categoryId == null || p.getCategory().getId().equals(categoryId);
            if (matchesQuery && matchesCategory && matchesStatus(p, status)) {
                result.add(p);
            }
        }
        return result;
    }

    public int countByStatus(List<Product> products, String status) {
        return filterProducts(products, null, status, null).size();
    }

    private boolean matchesStatus(Product product, String status) {
        String s = product.getStockStatus();
        switch (status) {
            case "active": return s.equals("ok") || s.equals("low");
            case "low": return s.equals("low");
            case "out": return s.equals("out");
            case "hidden": return s.equals("hidden");
            default: return true;
        }
    }

    /** The product if it exists AND belongs to this seller, otherwise null. */
    @Transactional(readOnly = true)
     public Product getProduct(Long productId, Long sellerId) {
        Optional<Product> found = productRepository.findById(productId);
        if (found.isPresent() && found.get().getSeller().getId().equals(sellerId) && !found.get().isArchived()) {
            return found.get();
        }
        return null;
    }

    /** Fills a form with a product's values (for the edit page). */
    public ProductForm toForm(Product product) {
        ProductForm form = new ProductForm();
        form.setName(product.getName());
        form.setDescription(product.getDescription());
        form.setCategoryId(product.getCategory().getId());
        form.setUnit(product.getUnit());
        form.setPrice(product.getPrice());
        form.setQuantity(product.getQuantity());
        form.setProductionDate(product.getProductionDate());
        form.setAvailability(product.isAvailability());
        return form;
    }

    /**
     * @param imageUrl the address returned by ImageStorageService.save(), or null for no image
     */
    @Transactional
    public Product create(ProductForm form, SellerProfile seller, String imageUrl) {
        Product product = new Product();
        product.setSeller(seller);
        applyForm(product, form);
        product.setImageUrl(imageUrl);
        product.setPublishedAt(LocalDateTime.now());   // the 24 hours start now
        return productRepository.save(product);
    }

    /**
     * @param imageUrl the product's image after the edit (new upload, the old one, or null when removed)
     * @return the saved product, or null if it isn't this seller's
     */
    @Transactional
    public Product update(Long productId, ProductForm form, Long sellerId, String imageUrl) {
        Product product = getProduct(productId, sellerId);
        if (product == null) {
            return null;
        }
        applyForm(product, form);
        product.setImageUrl(imageUrl);
        return productRepository.save(product);
    }

    /** Shows / hides the product in the shop (availability). @return the product, or null if it isn't this seller's */
    @Transactional
    public Product toggleAvailability(Long productId, Long sellerId) {
        Product product = getProduct(productId, sellerId);
        if (product == null) {
            return null;
        }
        product.setAvailability(!product.isAvailability());
        return productRepository.save(product);
    }

    /**
     * Deletes a product. A product that is part of an old order cannot be deleted
     * (the order still points to it) – the seller can hide it instead.
     *
     * @return null when it worked, otherwise an error message
     */
    @Transactional
    public String delete(Long productId, Long sellerId) {
        Product product = getProduct(productId, sellerId);
        if (product == null) {
            return "لم نجد هذا المنتج.";
        }
        if (orderRepository.existsByOrderItems_Product_Id(productId)) {
            return "لا يمكن حذف «" + product.getName() + "» لأنه موجود في طلبات سابقة. يمكنك إخفاءه من المتجر بدلاً من ذلك.";
        }
        productRepository.delete(product);
        return null;
    }

    private void applyForm(Product product, ProductForm form) {
        product.setName(form.getName());
        product.setDescription(form.getDescription());
        product.setCategory(categoryRepository.findById(form.getCategoryId()).orElseThrow());
        product.setUnit(form.getUnit());
        product.setPrice(form.getPrice());
        product.setQuantity(form.getQuantity());
        product.setProductionDate(form.getProductionDate());
        product.setAvailability(form.isAvailability());
    }

    /* ======================= Store profile ======================= */

    public StoreForm toStoreForm(SellerProfile profile) {
        StoreForm form = new StoreForm();
        form.setBusinessName(profile.getBusinessName());
        form.setSellerType(profile.getSellerType());
        form.setCity(profile.getCity());
        form.setAddress(profile.getAddress());
        form.setDescription(profile.getDescription());
        form.setOffersDelivery(profile.isOffersDelivery());
        form.setOffersPickup(profile.isOffersPickup());
        return form; // certificateExpiry stays empty: it is the date of a NEW file
    }

    /**
     * Saves the store profile (the SellerProfile is saved through the User's cascade).
     *
     * Health certificate (only when the type is «منتج منزلي»): when newCertificateName != null the new
     * file and its expiry date replace the old ones (the upload date is now). Otherwise the saved one stays.
     * For «مزارع» the certificate is not touched: it is kept, but hidden everywhere.
     *
     * @param newCertificateName the name returned by CertificateService.save(), or null
     * @return the name of an OLD certificate file that the controller must delete now, or null
     */
    @Transactional
    public String updateStore(Long userId, StoreForm form, String newCertificateName) {
        Optional<User> found = userRepository.findById(userId);
        if (!found.isPresent() || found.get().getSellerProfile() == null) {
            return null;
        }
        User user = found.get();
        SellerProfile profile = user.getSellerProfile();
        profile.setBusinessName(form.getBusinessName());
        profile.setSellerType(form.getSellerType());
        profile.setCity(form.getCity());
        profile.setAddress(form.getAddress() == null || form.getAddress().isEmpty() ? null : form.getAddress());
        profile.setDescription(form.getDescription() == null || form.getDescription().isEmpty() ? null : form.getDescription());
        profile.setOffersDelivery(form.isOffersDelivery());
        profile.setOffersPickup(form.isOffersPickup());

        String oldCertificate = null;
        if ("HOME_PRODUCER".equals(form.getSellerType()) && newCertificateName != null) {
            oldCertificate = setCertificate(profile, newCertificateName, form.getCertificateExpiry());
        }
        userRepository.save(user);
        return oldCertificate;
    }

    /**
     * Saves a new health certificate for the seller's store (used by the product form).
     *
     * @param newCertificateName the name returned by CertificateService.save()
     * @return the name of the OLD certificate file that the controller must delete now, or null
     */
    @Transactional
    public String replaceCertificate(Long userId, String newCertificateName, LocalDate expiry) {
        Optional<User> found = userRepository.findById(userId);
        if (!found.isPresent() || found.get().getSellerProfile() == null) {
            return null;
        }
        User user = found.get();
        String oldCertificate = setCertificate(user.getSellerProfile(), newCertificateName, expiry);
        userRepository.save(user);
        return oldCertificate;
    }

    /** Puts the new certificate on the store. @return the old file name (or null) */
    private String setCertificate(SellerProfile profile, String newCertificateName, LocalDate expiry) {
        String oldCertificate = profile.getHealthCertificatePath();
        profile.setHealthCertificatePath(newCertificateName);
        profile.setHealthCertificateExpiry(expiry);
        profile.setHealthCertificateUploadedAt(LocalDateTime.now());
        return oldCertificate;
    }
}