package com.axsos.hakora.controller;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import com.axsos.hakora.service.CatalogService;
import com.axsos.hakora.service.ExchangeRateService;

/** Public landing page (WEB-INF/home.jsp) – works for signed-in and signed-out visitors. */
@Controller
public class HomeController {

    private static final Logger log = LoggerFactory.getLogger(HomeController.class);
    static final int FEATURED_COUNT = 4;

    private final CatalogService catalogService;
    private final ExchangeRateService exchangeRateService;

    public HomeController(CatalogService catalogService, ExchangeRateService exchangeRateService) {
        this.catalogService = catalogService;
        this.exchangeRateService = exchangeRateService;
    }

    @GetMapping("/")
    public String home(Model model) {
        try {
            model.addAttribute("categories", catalogService.getCategories());
            model.addAttribute("featuredProducts", catalogService.getFeaturedProducts(FEATURED_COUNT));
        } catch (DataAccessException e) {
            // The landing page should still open if the database is unreachable.
            log.error("Could not load home page data", e);
            model.addAttribute("categories", List.of());
            model.addAttribute("featuredProducts", List.of());
        }
        // For the currency list in the header (display only; null = the page shows ₪ only)
        model.addAttribute("jodRate", exchangeRateService.getJodRate());
        model.addAttribute("usdRate", exchangeRateService.getUsdRate());
        model.addAttribute("eurRate", exchangeRateService.getEurRate());
        return "home.jsp";
    }

        @GetMapping("/vision")
    public String vision(Model model) {
        try {
            model.addAttribute("categories", catalogService.getCategories());
        } catch (DataAccessException e) {
            // Footer links are optional – the page should still open.
            log.error("Could not load categories for the vision page", e);
            model.addAttribute("categories", List.of());
        }
        return "vision.jsp";
    }
}
