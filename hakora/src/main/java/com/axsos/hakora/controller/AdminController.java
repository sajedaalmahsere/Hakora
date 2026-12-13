package com.axsos.hakora.controller;

import java.util.List;
import java.util.Map;

import org.springframework.core.io.Resource;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import com.axsos.hakora.dto.AdminOrderDetail;
import com.axsos.hakora.dto.AdminOrderRow;
import com.axsos.hakora.dto.AdminPageInfo;
import com.axsos.hakora.dto.AdminProductRow;
import com.axsos.hakora.dto.AdminSellerRow;
import com.axsos.hakora.dto.AdminUserRow;
import com.axsos.hakora.model.SellerProfile;
import com.axsos.hakora.service.AdminService;
import com.axsos.hakora.service.CertificateService;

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
 *   GET /admin/sellers/{id}/certificate  The store's health certificate file (home producers only, else 404)
 *   GET /admin/products       Products list (?q=  &state=all|onshow|soon|waiting|archived  &stock=all|available|unavailable
 *                                            &category=  &store=  &sort=newest|ending|price|store  &page=)
 *   GET /admin/orders         Orders list   (?q=  &status=all|PREPARING|READY|OUT_FOR_DELIVERY|DELIVERED|PICKED_UP|CANCELLED
 *                                            &method=all|DELIVERY|PICKUP  &period=all|today|7days|30days  &sort=newest|oldest|total  &page=)
 *   GET /admin/orders/{id}    One order     (404 page if not found, not a number, or an old status)
 * Wrong URL values fall back to the defaults; the lists show 20 rows per page.
 */
@Controller
@RequestMapping("/admin")
public class AdminController {

    private static final int MAX_SEARCH = 100;

    private final AdminService adminService;
    private final CertificateService certificateService;

    /** Spring gives the controller the services it needs (constructor injection). */
    public AdminController(AdminService adminService, CertificateService certificateService) {
        this.adminService = adminService;
        this.certificateService = certificateService;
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

    /** The store's health certificate, opened in a new tab. 404 when it's a farmer, has no file, or doesn't exist. */
    @GetMapping("/sellers/{id}/certificate")
    public ResponseEntity<Resource> sellerCertificate(@PathVariable String id) {
        Long storeId = toId(id);
        if (storeId == null) {
            return ResponseEntity.notFound().build();
        }
        SellerProfile store = adminService.getStoreProfile(storeId);
        if (store == null) {
            return ResponseEntity.notFound().build();
        }
        return certificateService.fileResponse(store);
    }

    /** Products list: 4 boxes, search, state pills, stock, category, store, sort and 20 per page. */
    @GetMapping("/products")
    public String products(@RequestParam(defaultValue = "") String q,
                           @RequestParam(defaultValue = "onshow") String state,
                           @RequestParam(defaultValue = "all") String stock,
                           @RequestParam(defaultValue = "") String category,
                           @RequestParam(defaultValue = "") String store,
                           @RequestParam(defaultValue = "newest") String sort,
                           @RequestParam(defaultValue = "1") String page,
                           Model model) {
        String search = cleanSearch(q);
        String chosenState = oneOf(state, AdminService.PRODUCT_STATES, "onshow");
        String chosenStock = oneOf(stock, new String[] { "all", "available", "unavailable" }, "all");
        String chosenSort = oneOf(sort, new String[] { "newest", "ending", "price", "store" }, "newest");
        Map<Long, String> categories = adminService.getCategoryChoices();
        Map<Long, String> stores = adminService.getStoreChoices();
        Long chosenCategory = toId(category.trim());
        if (chosenCategory != null && !categories.containsKey(chosenCategory)) {
            chosenCategory = null; // unknown category -> every category
        }
        Long chosenStore = toId(store.trim());
        if (chosenStore != null && !stores.containsKey(chosenStore)) {
            chosenStore = null; // unknown store -> every store
        }

        model.addAttribute("boxes", adminService.countProductStates("", "all", null, null));
        model.addAttribute("counts", adminService.countProductStates(search, chosenStock, chosenCategory, chosenStore));
        List<AdminProductRow> found = adminService.searchProducts(search, chosenState, chosenStock,
                chosenCategory, chosenStore, chosenSort);
        AdminPageInfo pageInfo = new AdminPageInfo(found.size(), AdminService.PAGE_SIZE, toPage(page));
        model.addAttribute("products", adminService.pageOf(found, pageInfo));
        model.addAttribute("pageInfo", pageInfo);
        model.addAttribute("categories", categories);
        model.addAttribute("stores", stores);
        model.addAttribute("q", search);
        model.addAttribute("state", chosenState);
        model.addAttribute("stock", chosenStock);
        model.addAttribute("category", chosenCategory);
        model.addAttribute("store", chosenStore);
        model.addAttribute("sort", chosenSort);
        return "admin-products.jsp";
    }

    /** Orders list: 4 boxes, search, status pills, method, period, sort and 20 per page. */
    @GetMapping("/orders")
    public String orders(@RequestParam(defaultValue = "") String q,
                         @RequestParam(defaultValue = "all") String status,
                         @RequestParam(defaultValue = "all") String method,
                         @RequestParam(defaultValue = "all") String period,
                         @RequestParam(defaultValue = "newest") String sort,
                         @RequestParam(defaultValue = "1") String page,
                         Model model) {
        String search = cleanSearch(q);
        String chosenStatus = oneOf(status, new String[] { "all", "PREPARING", "READY", "OUT_FOR_DELIVERY",
                "DELIVERED", "PICKED_UP", "CANCELLED" }, "all");
        String chosenMethod = oneOf(method, new String[] { "all", "DELIVERY", "PICKUP" }, "all");
        String chosenPeriod = oneOf(period, new String[] { "all", "today", "7days", "30days" }, "all");
        String chosenSort = oneOf(sort, new String[] { "newest", "oldest", "total" }, "newest");

        // the boxes and the status pills follow the search, method and period (not the chosen status)
        model.addAttribute("totals", adminService.orderTotals(search, chosenMethod, chosenPeriod));
        model.addAttribute("counts", adminService.countOrderStatuses(search, chosenMethod, chosenPeriod));
        List<AdminOrderRow> found = adminService.searchOrders(search, chosenStatus, chosenMethod, chosenPeriod, chosenSort);
        AdminPageInfo pageInfo = new AdminPageInfo(found.size(), AdminService.PAGE_SIZE, toPage(page));
        model.addAttribute("orders", adminService.pageOf(found, pageInfo));
        model.addAttribute("pageInfo", pageInfo);
        model.addAttribute("q", search);
        model.addAttribute("status", chosenStatus);
        model.addAttribute("method", chosenMethod);
        model.addAttribute("period", chosenPeriod);
        model.addAttribute("sort", chosenSort);
        return "admin-orders.jsp";
    }

    /** One order: tracker, buyer, store, delivery / pickup and payment, and its lines with the saved prices. */
    @GetMapping("/orders/{id}")
    public String order(@PathVariable String id, Model model, HttpServletResponse response) {
        Long orderId = toId(id);
        if (orderId == null) {
            return notFound(response);
        }
        AdminOrderDetail order = adminService.getOrderDetail(orderId);
        if (order == null) {
            return notFound(response); // not found, or an old PENDING / ACCEPTED / REJECTED order
        }
        model.addAttribute("order", order);
        return "admin-order.jsp";
    }

    /** The page number from the URL, or 1 when it isn't a number (AdminPageInfo keeps it in range). */
    private int toPage(String text) {
        try {
            return Integer.parseInt(text.trim());
        } catch (NumberFormatException e) {
            return 1;
        }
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
