package com.axsos.hakora.controller;

import java.util.ArrayList;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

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

    public ProductController(CatalogService catalogService, ExchangeRateService exchangeRateService) {
        this.catalogService = catalogService;
        this.exchangeRateService = exchangeRateService;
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
    public String productDetails(@PathVariable("id") Long id, Model model) {
        try {
            Product product = catalogService.getListedProduct(id);
            if (product == null) {
                return "redirect:/products";
            }
            model.addAttribute("product", product);
            model.addAttribute("relatedProducts", catalogService.getRelatedProducts(product, RELATED_COUNT));
            model.addAttribute("categories", catalogService.getCategories());
        } catch (DataAccessException e) {
            log.error("Could not load product {}", id, e);
            return "redirect:/products";
        }
        addRates(model);
        return "product-details.jsp";
    }

    /** For the currency list in the header (display only; null = the page shows ₪ only). */
    private void addRates(Model model) {
        model.addAttribute("jodRate", exchangeRateService.getJodRate());
        model.addAttribute("usdRate", exchangeRateService.getUsdRate());
        model.addAttribute("eurRate", exchangeRateService.getEurRate());
    }
}