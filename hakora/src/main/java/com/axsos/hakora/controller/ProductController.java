package com.axsos.hakora.controller;

import java.security.Principal;
import java.util.ArrayList;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestParam;

import com.axsos.hakora.dto.AiReviewResult;
import com.axsos.hakora.service.AiPhotoService;
import com.axsos.hakora.model.Product;
import com.axsos.hakora.service.CatalogService;
import com.axsos.hakora.service.ExchangeRateService;

/**
 * Products listing (WEB-INF/products.jsp) and product details (WEB-INF/product-details.jsp).
 * Both are public pages – no login needed.
 *
 * The listing sends ALL listed products once. Search (?q=), category (?category=id),
 * city, price range and sorting (?sort=new|asc|desc) are done in the browser by /js/products.js,
 * which reads those URL parameters – so links like /products?category=3 work.
 */
@Controller
public class ProductController {

    private static final Logger log = LoggerFactory.getLogger(ProductController.class);
    static final int RELATED_COUNT = 4;

    private final CatalogService catalogService;
    private final ExchangeRateService exchangeRateService;
    private final AiPhotoService aiPhotoService;

    public ProductController(CatalogService catalogService, ExchangeRateService exchangeRateService,
                             AiPhotoService aiPhotoService) {
        this.catalogService = catalogService;
        this.exchangeRateService = exchangeRateService;
        this.aiPhotoService = aiPhotoService;
    }

    @GetMapping("/products")
    public String products(Model model) {
        try {
            model.addAttribute("products", catalogService.getListedProducts());
            model.addAttribute("categories", catalogService.getCategories());
        } catch (DataAccessException e) {
            // Database problem: show the page with its empty state instead of an error page.
            model.addAttribute("products", new ArrayList<>());
            model.addAttribute("categories", new ArrayList<>());
        }
        addRates(model);
        return "products.jsp";
    }

    /** A product that doesn't exist, or is hidden by its seller, sends the visitor back to the list. */
    @GetMapping("/products/{id}")
    public String productDetails(@PathVariable("id") Long id, Principal principal, Model model) {
        try {
            Product product = catalogService.getListedProduct(id);
            if (product == null) {
                return "redirect:/products";
            }
            model.addAttribute("product", product);
            // true when a seller opens a product of their own store: the page hides «أضف إلى السلة».
            // Display only – CartService and OrderService refuse it on the server anyway.
            model.addAttribute("ownProduct", isOwnProduct(product, principal));
            model.addAttribute("relatedProducts", catalogService.getRelatedProducts(product, RELATED_COUNT));
            model.addAttribute("categories", catalogService.getCategories());
        } catch (DataAccessException e) {
            log.error("Could not load product {}", id, e);
            return "redirect:/products";
        }
        addRates(model);
        return "product-details.jsp";
    }

    /** true when the signed-in user (principal.getName() is the email) is the seller of this product. */
    private boolean isOwnProduct(Product product, Principal principal) {
        if (principal == null || product.getSeller() == null || product.getSeller().getUser() == null) {
            return false;
        }
        String sellerEmail = product.getSeller().getUser().getEmail();
        return sellerEmail != null && sellerEmail.equalsIgnoreCase(principal.getName());
    }

    /** For the currency list in the header (display only; null = the page shows ₪ only). */
    private void addRates(Model model) {
        model.addAttribute("jodRate", exchangeRateService.getJodRate());
        model.addAttribute("usdRate", exchangeRateService.getUsdRate());
        model.addAttribute("eurRate", exchangeRateService.getEurRate());
    }

    /**
     * AJAX: the AI's opinion about the product's photo, e.g. GET /products/5/ai-review?lang=ar
     * It returns JSON, not a page. product-ai.js calls it when the buyer clicks "Ask the AI".
     */
    @GetMapping("/products/{id}/ai-review")
    public ResponseEntity<AiReviewResult> aiReview(@PathVariable("id") Long id,
                                                @RequestParam(value = "lang", defaultValue = "ar") String lang) {
        Product product = catalogService.getListedProduct(id);
        if (product == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(aiPhotoService.review(product, "en".equals(lang) ? "en" : "ar"));
    }
}