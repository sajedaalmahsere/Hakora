package com.axsos.hakora.controller;

import java.util.ArrayList;

import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import com.axsos.hakora.service.CatalogService;

/**
 * Products listing (WEB-INF/products.jsp). Public page – no login needed.
 *
 * The controller sends ALL listed products once. Search (?q=), category (?category=id),
 * city, price range and sorting (?sort=new|asc|desc) are done in the browser by /js/products.js,
 * which reads those URL parameters – so links like /products?category=3 work.
 */
@Controller
public class ProductController {

    private final CatalogService catalogService;

    public ProductController(CatalogService catalogService) {
        this.catalogService = catalogService;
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
        return "products.jsp";
    }
}
