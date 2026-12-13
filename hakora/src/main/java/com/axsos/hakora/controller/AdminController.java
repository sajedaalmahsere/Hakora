package com.axsos.hakora.controller;

import java.util.List;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.axsos.hakora.dto.AdminSellerRow;
import com.axsos.hakora.dto.AdminUserRow;
import com.axsos.hakora.service.AdminService;

import jakarta.servlet.http.HttpServletResponse;

/**
 * The READ-ONLY admin dashboard. Only GET requests: nothing here changes data.
 * SecurityConfig lets only the ADMIN account in ("/admin/**").
 * All numbers come from AdminService (calculated on the server); the JSPs only show them.
 *
 *   GET /admin                Overview
 *   GET /admin/users          Users list    (?q=  &role=all|BUYER|SELLER)
 *   GET /admin/users/{id}     One user      (404 page if not found or if it's an admin)
 *   GET /admin/sellers        Sellers list  (?q=  &type=all|FARMER|HOME_PRODUCER  &city=  &sort=orders|sales|products)
 *   GET /admin/sellers/{id}   One store     ({id} = SellerProfile id; 404 page if not found)
 */
@Controller
@RequestMapping("/admin")
public class AdminController {

    private static final int MAX_SEARCH = 100;

    private final AdminService adminService;

    /** Spring gives the controller the service it needs (constructor injection). */
    public AdminController(AdminService adminService) {
        this.adminService = adminService;
    }

    /** Overview: stat cards, charts, latest orders, best stores, newest accounts. */
    @GetMapping({ "", "/" })
    public String overview(Model model) {
        model.addAttribute("overview", adminService.getOverview());
        return "admin-overview.jsp";
    }

    /** Users list with search and the role pills. */
    @GetMapping("/users")
    public String users(@RequestParam(defaultValue = "") String q,
                        @RequestParam(defaultValue = "all") String role,
                        Model model) {
        String search = cleanSearch(q);
        String chosenRole = oneOf(role, new String[] { "all", "BUYER", "SELLER" }, "all");

        List<AdminUserRow> found = adminService.searchUsers(search);
        model.addAttribute("countAll", adminService.countRole(found, "all"));
        model.addAttribute("countBuyers", adminService.countRole(found, "BUYER"));
        model.addAttribute("countSellers", adminService.countRole(found, "SELLER"));
        List<AdminUserRow> shown = adminService.filterRole(found, chosenRole);
        model.addAttribute("users", shown);
        model.addAttribute("shownCount", shown.size());
        model.addAttribute("q", search);
        model.addAttribute("role", chosenRole);
        return "admin-users.jsp";
    }

    /** One buyer or seller account. */
    @GetMapping("/users/{id}")
    public String user(@PathVariable String id, Model model, HttpServletResponse response) {
        Long userId = toId(id);
        if (userId == null) {
            return notFound(response);
        }
        AdminUserRow user = adminService.getUser(userId);
        if (user == null) {
            return notFound(response);
        }
        model.addAttribute("user", user);
        if (user.isSeller()) {
            // the store side: the store, its received orders; plus what the seller bought (only shown if any)
            if (user.getStoreId() != null) {
                model.addAttribute("store", adminService.getStore(user.getStoreId()));
                model.addAttribute("orders", adminService.getStoreOrders(user.getStoreId()));
            }
            model.addAttribute("purchases", adminService.getPurchases(userId));
        } else {
            model.addAttribute("addresses", adminService.getAddresses(userId));
            model.addAttribute("orders", adminService.getPurchases(userId));
        }
        return "admin-user.jsp";
    }

    /** Sellers list with search, city, sort and the type pills. */
    @GetMapping("/sellers")
    public String sellers(@RequestParam(defaultValue = "") String q,
                          @RequestParam(defaultValue = "all") String type,
                          @RequestParam(defaultValue = "") String city,
                          @RequestParam(defaultValue = "orders") String sort,
                          Model model) {
        String search = cleanSearch(q);
        String chosenType = oneOf(type, new String[] { "all", "FARMER", "HOME_PRODUCER" }, "all");
        String chosenSort = oneOf(sort, new String[] { "orders", "sales", "products" }, "orders");
        List<String> cities = adminService.getSellerCities();
        String chosenCity = "";
        if (cities.contains(city.trim())) {
            chosenCity = city.trim();
        }

        List<AdminSellerRow> found = adminService.searchSellers(search, chosenCity);
        model.addAttribute("countAll", adminService.countType(found, "all"));
        model.addAttribute("countFarmers", adminService.countType(found, "FARMER"));
        model.addAttribute("countHome", adminService.countType(found, "HOME_PRODUCER"));
        List<AdminSellerRow> shown = adminService.filterType(found, chosenType);
        adminService.sortSellers(shown, chosenSort);
        model.addAttribute("sellers", shown);
        model.addAttribute("shownCount", shown.size());
        model.addAttribute("cities", cities);
        model.addAttribute("q", search);
        model.addAttribute("type", chosenType);
        model.addAttribute("city", chosenCity);
        model.addAttribute("sort", chosenSort);
        return "admin-sellers.jsp";
    }

    /** One store: numbers, status bars, all its products and its orders. */
    @GetMapping("/sellers/{id}")
    public String seller(@PathVariable String id, Model model, HttpServletResponse response) {
        Long storeId = toId(id);
        if (storeId == null) {
            return notFound(response);
        }
        AdminSellerRow store = adminService.getStore(storeId);
        if (store == null) {
            return notFound(response);
        }
        model.addAttribute("store", store);
        model.addAttribute("statusBars", adminService.getStoreStatusBars(storeId));
        model.addAttribute("products", adminService.getStoreProducts(storeId));
        model.addAttribute("orders", adminService.getStoreOrders(storeId));
        return "admin-seller.jsp";
    }

    /** Status 404 and the "not found" page. */
    private String notFound(HttpServletResponse response) {
        response.setStatus(HttpServletResponse.SC_NOT_FOUND);
        return "404.jsp";
    }

    /** The id from the URL as a number, or null when it isn't one (e.g. /admin/users/abc). */
    private Long toId(String text) {
        try {
            return Long.valueOf(text);
        } catch (NumberFormatException e) {
            return null;
        }
    }

    /** The search text without spaces at the ends, at most 100 characters. */
    private String cleanSearch(String q) {
        String search = q.trim();
        if (search.length() > MAX_SEARCH) {
            search = search.substring(0, MAX_SEARCH);
        }
        return search;
    }

    /** value if it is one of the allowed values, otherwise the default (wrong URL values fall back). */
    private String oneOf(String value, String[] allowed, String fallback) {
        for (String option : allowed) {
            if (option.equals(value)) {
                return option;
            }
        }
        return fallback;
    }
}
