package com.axsos.hakora.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.axsos.hakora.dto.AdminAddressRow;
import com.axsos.hakora.dto.AdminOrderDetail;
import com.axsos.hakora.dto.AdminOrderItemRow;
import com.axsos.hakora.dto.AdminOrderRow;
import com.axsos.hakora.dto.AdminPageInfo;
import com.axsos.hakora.dto.AdminOverview;
import com.axsos.hakora.dto.AdminProductRow;
import com.axsos.hakora.dto.AdminSellerRow;
import com.axsos.hakora.dto.AdminStats;
import com.axsos.hakora.dto.AdminUserRow;
import com.axsos.hakora.dto.BarItem;
import com.axsos.hakora.model.Address;
import com.axsos.hakora.model.Category;
import com.axsos.hakora.model.Order;
import com.axsos.hakora.model.OrderItem;
import com.axsos.hakora.model.OrderStatus;
import com.axsos.hakora.model.Product;
import com.axsos.hakora.model.SellerProfile;
import com.axsos.hakora.model.User;
import com.axsos.hakora.repository.AddressRepository;
import com.axsos.hakora.repository.CategoryRepository;
import com.axsos.hakora.repository.OrderRepository;
import com.axsos.hakora.repository.ProductRepository;
import com.axsos.hakora.repository.SellerProfileRepository;
import com.axsos.hakora.repository.UserRepository;

/**
 * All numbers of the READ-ONLY admin dashboard. Nothing here changes the database.
 * The data is small, so every list is loaded with the existing repository methods and counted with for loops.
 *
 * DEFINITIONS (used everywhere on the admin pages)
 * - Shown order    = status PREPARING, READY, OUT_FOR_DELIVERY, DELIVERED, PICKED_UP or CANCELLED.
 *                    The old statuses PENDING, ACCEPTED and REJECTED are no longer used: orders that still
 *                    have them are left out of every admin page and number (they are not changed).
 * - Completed order = status DELIVERED or PICKED_UP.
 * - Active order    = status PREPARING, READY or OUT_FOR_DELIVERY.
 * - Sales           = sum of totalPrice of the completed orders.
 * - Average order   = sales / number of completed orders (0 when there are none), 2 decimals.
 * - Product on show = NOT archived AND NOT expired (Product.isExpired()). A product without publishedAt is an
 *                     old product with no lifetime: it counts as on show. Every product count uses "on show",
 *                     split into available / not available.
 * - Available       = availability is on AND (quantity is empty OR quantity > 0) – the same rule as the shop.
 * - Ending soon     = on show AND getHoursLeft() between 1 and 6.
 * - Waiting cleanup = not archived AND expired (ProductCleanupService runs every 10 minutes).
 * - Archived        = archived == true (expired, but part of an order).
 * - Orders with archived or deleted products still count in every order and sales number.
 * - Last 7 days     = orders grouped by the date of createdAt: today and the 6 days before.
 * - Lists (/admin/products, /admin/orders) show 20 rows per page.
 * - Every order has the products of ONE seller (checkout makes one order per seller), so
 *   Order.getSeller() is the store that received it.
 */
@Service
@Transactional(readOnly = true)
public class AdminService {

    /** The statuses the admin pages show, in this order. */
    private static final OrderStatus[] SHOWN_STATUSES = {
            OrderStatus.PREPARING, OrderStatus.READY, OrderStatus.OUT_FOR_DELIVERY,
            OrderStatus.DELIVERED, OrderStatus.PICKED_UP, OrderStatus.CANCELLED };

    /** The "orders per status" charts leave out «تم الاستلام»; picked-up orders still count everywhere else. */
    private static boolean onStatusChart(OrderStatus status) {
        return status != OrderStatus.PICKED_UP;
    }

    /** "Ending soon" = this many hours left or fewer. */
    public static final long SOON_HOURS = 6;

    private static final Locale ARABIC = Locale.forLanguageTag("ar");
    private static final DateTimeFormatter DATE_AR = DateTimeFormatter.ofPattern("d MMMM yyyy", ARABIC);
    private static final DateTimeFormatter DATE_EN = DateTimeFormatter.ofPattern("d MMM yyyy", Locale.ENGLISH);
    private static final DateTimeFormatter TIME = DateTimeFormatter.ofPattern("HH:mm");

    /** Rows per page on the products and orders lists. */
    public static final int PAGE_SIZE = 20;

    /** The state choices of /admin/products ("onshow" is the default). */
    public static final String[] PRODUCT_STATES = { "all", "onshow", "soon", "waiting", "archived" };

    private final UserRepository userRepository;
    private final SellerProfileRepository sellerProfileRepository;
    private final ProductRepository productRepository;
    private final OrderRepository orderRepository;
    private final AddressRepository addressRepository;
    private final CategoryRepository categoryRepository;
    private final OrderService orderService;
    private final CertificateService certificateService;

    /** Spring gives the service the repositories it reads from, and OrderService for the order tracker (constructor injection). */
    public AdminService(UserRepository userRepository, SellerProfileRepository sellerProfileRepository,
                        ProductRepository productRepository, OrderRepository orderRepository,
                        AddressRepository addressRepository, CategoryRepository categoryRepository,
                        OrderService orderService, CertificateService certificateService) {
        this.userRepository = userRepository;
        this.sellerProfileRepository = sellerProfileRepository;
        this.productRepository = productRepository;
        this.orderRepository = orderRepository;
        this.addressRepository = addressRepository;
        this.categoryRepository = categoryRepository;
        this.orderService = orderService;
        this.certificateService = certificateService;
    }

    /* =====================================================================
       Small rules (the definitions above)
       ===================================================================== */

    /** True for the 6 statuses the admin pages show (not the old PENDING / ACCEPTED / REJECTED). */
    private boolean isShown(Order order) {
        for (OrderStatus status : SHOWN_STATUSES) {
            if (status.name().equals(order.getOrderStatus())) {
                return true;
            }
        }
        return false;
    }

    /** True for DELIVERED or PICKED_UP. */
    private boolean isCompleted(Order order) {
        String s = order.getOrderStatus();
        return "DELIVERED".equals(s) || "PICKED_UP".equals(s);
    }

    /** True for PREPARING, READY or OUT_FOR_DELIVERY. */
    private boolean isActive(Order order) {
        String s = order.getOrderStatus();
        return "PREPARING".equals(s) || "READY".equals(s) || "OUT_FOR_DELIVERY".equals(s);
    }

    /** True for CANCELLED. */
    private boolean isCancelled(Order order) {
        return "CANCELLED".equals(order.getOrderStatus());
    }

    /** On show = not archived and not expired. */
    private boolean isOnShow(Product product) {
        return !product.isArchived() && !product.isExpired();
    }

    /** Waiting cleanup = not archived but expired. */
    private boolean isWaiting(Product product) {
        return !product.isArchived() && product.isExpired();
    }

    /** Ending soon = on show and 1–6 hours left. */
    private boolean isEndingSoon(Product product) {
        if (!isOnShow(product)) {
            return false;
        }
        Long hours = product.getHoursLeft();
        return hours != null && hours >= 1 && hours <= SOON_HOURS;
    }

    /** Available = availability on and stock empty (not counted) or above 0. */
    private boolean isAvailable(Product product) {
        if (!product.isAvailability()) {
            return false;
        }
        Integer quantity = product.getQuantity();
        return quantity == null || quantity > 0;
    }

    /** The order total, 0 when empty. */
    private BigDecimal totalOf(Order order) {
        if (order.getTotalPrice() == null) {
            return BigDecimal.ZERO;
        }
        return order.getTotalPrice();
    }

    /** sales / count with 2 decimals, or 0 when count is 0. */
    private BigDecimal average(BigDecimal sales, long count) {
        if (count == 0) {
            return BigDecimal.ZERO.setScale(2);
        }
        return sales.divide(BigDecimal.valueOf(count), 2, RoundingMode.HALF_UP);
    }

    /** part as a whole percent of whole (0 when whole is 0). */
    private int percent(long part, long whole) {
        if (whole <= 0) {
            return 0;
        }
        return (int) Math.round(part * 100.0 / whole);
    }

    /** «مزارع» or «منتج منزلي». */
    private String typeLabel(String sellerType) {
        if ("HOME_PRODUCER".equals(sellerType)) {
            return "منتج منزلي";
        }
        return "مزارع";
    }

    /**
     * The Arabic "hours left" text: 1 «باقي ساعة», 2 «باقي ساعتين», 3–10 «باقي 5 ساعات», 11+ «باقي 12 ساعة».
     * (i18n-auto.js turns it into "1 hour left" / "5 hours left".)
     */
    public static String hoursText(long hours) {
        if (hours == 1) {
            return "باقي ساعة";
        }
        if (hours == 2) {
            return "باقي ساعتين";
        }
        if (hours >= 3 && hours <= 10) {
            return "باقي " + hours + " ساعات";
        }
        return "باقي " + hours + " ساعة";
    }

    /** True when text contains the search words (ignoring upper/lower case). */
    private boolean matches(String text, String query) {
        if (text == null) {
            return false;
        }
        return text.toLowerCase(Locale.ROOT).contains(query);
    }

    /** All orders with one of the 6 shown statuses. */
    private List<Order> loadShownOrders() {
        List<Order> result = new ArrayList<>();
        for (Order order : orderRepository.findAll()) {
            if (isShown(order)) {
                result.add(order);
            }
        }
        return result;
    }

    /** Keeps only the orders with one of the 6 shown statuses. */
    private List<Order> onlyShown(List<Order> orders) {
        List<Order> result = new ArrayList<>();
        for (Order order : orders) {
            if (isShown(order)) {
                result.add(order);
            }
        }
        return result;
    }

    /** All buyer and seller accounts (no admins), newest (highest id) first. */
    private List<User> loadPeople() {
        List<User> result = new ArrayList<>();
        for (User user : userRepository.findAll()) {
            if (UserService.ROLE_BUYER.equals(user.getRole()) || UserService.ROLE_SELLER.equals(user.getRole())) {
                result.add(user);
            }
        }
        result.sort((a, b) -> Long.compare(b.getId(), a.getId()));
        return result;
    }

    /* =====================================================================
       Totals: counted once per request from all orders and products
       ===================================================================== */

    /** Counts per buyer (user id) and per store (SellerProfile id). */
    private static class Totals {
        Map<Long, Long> buyerOrders = new HashMap<>();
        Map<Long, Long> buyerActive = new HashMap<>();
        Map<Long, BigDecimal> buyerSpent = new HashMap<>();
        Map<Long, Long> storeOrders = new HashMap<>();
        Map<Long, Long> storeActive = new HashMap<>();
        Map<Long, Long> storeCompleted = new HashMap<>();
        Map<Long, BigDecimal> storeSales = new HashMap<>();
        Map<Long, Long> storeOnShow = new HashMap<>();
        Map<Long, Long> storeAvailable = new HashMap<>();
        Map<Long, Long> storeNotAvailable = new HashMap<>();
        Map<Long, Long> storeSoon = new HashMap<>();
        Map<Long, Long> addressCount = new HashMap<>();
        Map<Long, Address> mainAddress = new HashMap<>();
    }

    /** Adds 1 to the count of key. */
    private void addOne(Map<Long, Long> map, Long key) {
        Long old = map.get(key);
        if (old == null) {
            map.put(key, 1L);
        } else {
            map.put(key, old + 1);
        }
    }

    /** Adds money to the sum of key. */
    private void addMoney(Map<Long, BigDecimal> map, Long key, BigDecimal money) {
        BigDecimal old = map.get(key);
        if (old == null) {
            map.put(key, money);
        } else {
            map.put(key, old.add(money));
        }
    }

    /** The count of key, 0 when missing. */
    private long countOf(Map<Long, Long> map, Long key) {
        Long value = map.get(key);
        if (value == null) {
            return 0;
        }
        return value;
    }

    /** The money of key, 0 when missing. */
    private BigDecimal moneyOf(Map<Long, BigDecimal> map, Long key) {
        BigDecimal value = map.get(key);
        if (value == null) {
            return BigDecimal.ZERO;
        }
        return value;
    }

    /** Counts the given orders, and all products and addresses, per buyer and per store. */
    private Totals countEverything(List<Order> orders) {
        Totals t = new Totals();

        for (Order order : orders) {
            if (order.getCustomer() != null) {
                Long buyerId = order.getCustomer().getId();
                addOne(t.buyerOrders, buyerId);
                if (isActive(order)) {
                    addOne(t.buyerActive, buyerId);
                }
                if (isCompleted(order)) {
                    addMoney(t.buyerSpent, buyerId, totalOf(order));
                }
            }
            SellerProfile store = order.getSeller();
            if (store != null) {
                Long storeId = store.getId();
                addOne(t.storeOrders, storeId);
                if (isActive(order)) {
                    addOne(t.storeActive, storeId);
                }
                if (isCompleted(order)) {
                    addOne(t.storeCompleted, storeId);
                    addMoney(t.storeSales, storeId, totalOf(order));
                }
            }
        }

        for (Product product : productRepository.findAll()) {
            if (product.getSeller() == null || !isOnShow(product)) {
                continue;
            }
            Long storeId = product.getSeller().getId();
            addOne(t.storeOnShow, storeId);
            if (isAvailable(product)) {
                addOne(t.storeAvailable, storeId);
            } else {
                addOne(t.storeNotAvailable, storeId);
            }
            if (isEndingSoon(product)) {
                addOne(t.storeSoon, storeId);
            }
        }

        // Buyer city: the address marked as default, otherwise the first saved one (lowest id).
        for (Address address : addressRepository.findAll()) {
            if (address.getUser() == null) {
                continue;
            }
            Long userId = address.getUser().getId();
            addOne(t.addressCount, userId);
            Address chosen = t.mainAddress.get(userId);
            if (chosen == null) {
                t.mainAddress.put(userId, address);
            } else if (address.isDefault() && !chosen.isDefault()) {
                t.mainAddress.put(userId, address);
            } else if (address.isDefault() == chosen.isDefault() && address.getId() < chosen.getId()) {
                t.mainAddress.put(userId, address);
            }
        }
        return t;
    }

    /* =====================================================================
       Turning entities into view rows
       ===================================================================== */

    /** One order as a table row. */
    private AdminOrderRow toOrderRow(Order order) {
        AdminOrderRow row = new AdminOrderRow();
        row.setId(order.getId());
        if (order.getCustomer() != null) {
            row.setBuyerId(order.getCustomer().getId());
            row.setBuyerName(order.getCustomer().getFullName());
        }
        SellerProfile store = order.getSeller();
        if (store != null) {
            row.setSellerId(store.getId());
            row.setSellerName(store.getBusinessName());
        }
        row.setDateAr(order.getCreatedAtText());
        if (order.getCreatedAt() != null) {
            row.setDateEn(order.getCreatedAt().format(DATE_EN));
        } else {
            row.setDateEn("");
        }
        row.setPickup(order.isPickup());
        row.setPayOnPickup(Order.CASH_ON_PICKUP.equals(order.getPaymentMethod()));
        row.setTotal(totalOf(order));
        row.setItemCount(order.getOrderItems().size());
        row.setStatus(order.getOrderStatus());
        row.setStatusLabel(order.getStatusLabel());
        return row;
    }

    /** A list of orders as table rows (same order). */
    private List<AdminOrderRow> toOrderRows(List<Order> orders) {
        List<AdminOrderRow> rows = new ArrayList<>();
        for (Order order : orders) {
            rows.add(toOrderRow(order));
        }
        return rows;
    }

    /** One store with its numbers. */
    private AdminSellerRow toSellerRow(SellerProfile store, Totals t) {
        AdminSellerRow row = new AdminSellerRow();
        Long id = store.getId();
        row.setId(id);
        row.setBusinessName(store.getBusinessName());
        row.setSellerType(store.getSellerType());
        row.setSellerTypeLabel(typeLabel(store.getSellerType()));
        row.setCity(store.getCity());
        row.setAddress(store.getAddress());
        row.setDescription(store.getDescription());
        row.setOffersDelivery(store.isOffersDelivery());
        row.setOffersPickup(store.isOffersPickup());
        User owner = store.getUser();
        if (owner != null) {
            row.setUserId(owner.getId());
            row.setOwnerName(owner.getFullName());
            row.setOwnerEmail(owner.getEmail());
            row.setOwnerPhone(owner.getPhone());
        }
        row.setProductsOnShow(countOf(t.storeOnShow, id));
        row.setProductsAvailable(countOf(t.storeAvailable, id));
        row.setProductsNotAvailable(countOf(t.storeNotAvailable, id));
        row.setProductsEndingSoon(countOf(t.storeSoon, id));
        row.setOrderCount(countOf(t.storeOrders, id));
        row.setActiveOrders(countOf(t.storeActive, id));
        row.setCompletedOrders(countOf(t.storeCompleted, id));
        row.setSales(moneyOf(t.storeSales, id));
        row.setAverage(average(row.getSales(), row.getCompletedOrders()));

        // Health certificate: the status comes from ONE place (CertificateService). Farmers always get NONE.
        row.setCertificateStatus(certificateService.statusOf(store));
        if (!row.getCertificateStatus().equals(CertificateService.NONE)) {
            row.setCertificateExpiry(store.getHealthCertificateExpiry());
            if (store.getHealthCertificateUploadedAt() != null) {
                row.setCertificateUploadedAt(store.getHealthCertificateUploadedAt().toLocalDate());
            }
        }
        return row;
    }

    /** One buyer or seller account with its numbers. */
    private AdminUserRow toUserRow(User user, Totals t) {
        AdminUserRow row = new AdminUserRow();
        Long id = user.getId();
        row.setId(id);
        row.setFullName(user.getFullName());
        row.setEmail(user.getEmail());
        row.setPhone(user.getPhone());
        row.setRole(user.getRole());
        row.setAddressCount(countOf(t.addressCount, id));

        SellerProfile store = user.getSellerProfile();
        if (UserService.ROLE_SELLER.equals(user.getRole()) && store != null) {
            Long storeId = store.getId();
            row.setStoreId(storeId);
            row.setStoreName(store.getBusinessName());
            row.setSellerType(store.getSellerType());
            row.setSellerTypeLabel(typeLabel(store.getSellerType()));
            row.setCity(store.getCity());
            row.setOrderCount(countOf(t.storeOrders, storeId));    // orders RECEIVED
            row.setActiveOrders(countOf(t.storeActive, storeId));
            row.setAmount(moneyOf(t.storeSales, storeId));         // sales
            row.setProductsOnShow(countOf(t.storeOnShow, storeId));
        } else {
            Address main = t.mainAddress.get(id);
            if (main != null) {
                row.setCity(main.getCity());
            }
            row.setOrderCount(countOf(t.buyerOrders, id));         // orders PLACED
            row.setActiveOrders(countOf(t.buyerActive, id));
            row.setAmount(moneyOf(t.buyerSpent, id));              // purchases
        }
        if (row.getCity() != null && row.getCity().isBlank()) {
            row.setCity(null);
        }
        return row;
    }

    /** One product with its 24-hour state. */
    private AdminProductRow toProductRow(Product product) {
        AdminProductRow row = new AdminProductRow();
        row.setId(product.getId());
        row.setName(product.getName());
        if (product.getCategory() != null) {
            row.setCategoryName(product.getCategory().getName());
        }
        row.setPrice(product.getPrice());
        row.setUnit(product.getUnit());
        row.setQuantity(product.getQuantity());
        if (product.getProductionDate() != null) {
            row.setProductionDateAr(product.getProductionDate().format(DATE_AR));
            row.setProductionDateEn(product.getProductionDate().format(DATE_EN));
        }
        row.setAvailable(isAvailable(product));
        row.setImageUrl(product.getImageUrl());
        if (product.getSeller() != null) {
            row.setStoreId(product.getSeller().getId());
            row.setStoreName(product.getSeller().getBusinessName());
        }

        Long hours = product.getHoursLeft();
        row.setHoursLeft(hours);
        if (product.isArchived()) {
            row.setLifeState("archived");
        } else if (product.isExpired()) {
            row.setLifeState("waiting");
        } else if (hours == null) {
            row.setLifeState("old");
        } else {
            if (hours <= SOON_HOURS) {
                row.setLifeState("soon");
            } else {
                row.setLifeState("show");
            }
            row.setHoursText(hoursText(hours));
        }
        return row;
    }

    /* =====================================================================
       Overview (/admin)
       ===================================================================== */

    /** Every number and list of the overview page. */
    public AdminOverview getOverview() {
        AdminOverview overview = new AdminOverview();
        AdminStats stats = new AdminStats();
        List<Order> orders = loadShownOrders();
        Totals totals = countEverything(orders);

        // ---- users ----
        List<User> people = loadPeople();
        for (User user : people) {
            if (UserService.ROLE_SELLER.equals(user.getRole())) {
                stats.setSellers(stats.getSellers() + 1);
            } else {
                stats.setBuyers(stats.getBuyers() + 1);
            }
        }
        stats.setUsers(people.size());

        // ---- stores ----
        List<SellerProfile> stores = sellerProfileRepository.findAll();
        Map<String, Long> storesPerCity = new HashMap<>();
        for (SellerProfile store : stores) {
            if ("HOME_PRODUCER".equals(store.getSellerType())) {
                stats.setHomeProducers(stats.getHomeProducers() + 1);
            } else {
                stats.setFarmers(stats.getFarmers() + 1);
            }
            if (store.isOffersDelivery()) {
                stats.setStoresDelivering(stats.getStoresDelivering() + 1);
            }
            if (store.isOffersPickup()) {
                stats.setStoresPickup(stats.getStoresPickup() + 1);
            }
            String city = store.getCity();
            if (city != null && !city.isBlank()) {
                city = city.trim();
                Long old = storesPerCity.get(city);
                storesPerCity.put(city, old == null ? 1L : old + 1);
            }
        }
        stats.setStores(stores.size());

        // ---- products ----
        Map<Long, Long> onShowPerCategory = new HashMap<>();
        List<Product> soonProducts = new ArrayList<>();
        for (Product product : productRepository.findAll()) {
            if (product.isArchived()) {
                stats.setProductsArchived(stats.getProductsArchived() + 1);
            } else if (isWaiting(product)) {
                stats.setProductsWaiting(stats.getProductsWaiting() + 1);
            } else {
                // on show
                stats.setProductsOnShow(stats.getProductsOnShow() + 1);
                if (isAvailable(product)) {
                    stats.setProductsAvailable(stats.getProductsAvailable() + 1);
                } else {
                    stats.setProductsNotAvailable(stats.getProductsNotAvailable() + 1);
                }
                if (product.getPublishedAt() == null) {
                    stats.setProductsOld(stats.getProductsOld() + 1);
                }
                if (isEndingSoon(product)) {
                    stats.setProductsEndingSoon(stats.getProductsEndingSoon() + 1);
                    soonProducts.add(product);
                }
                if (product.getCategory() != null) {
                    addOne(onShowPerCategory, product.getCategory().getId());
                }
            }
        }

        // ---- orders ----
        BigDecimal sales = BigDecimal.ZERO;
        long[] perStatus = new long[SHOWN_STATUSES.length];
        for (Order order : orders) {
            if (isActive(order)) {
                stats.setActiveOrders(stats.getActiveOrders() + 1);
            }
            if (isCompleted(order)) {
                stats.setCompletedOrders(stats.getCompletedOrders() + 1);
                sales = sales.add(totalOf(order));
            }
            if (isCancelled(order)) {
                stats.setCancelledOrders(stats.getCancelledOrders() + 1);
            }
            if (order.isPickup()) {
                stats.setPickupOrders(stats.getPickupOrders() + 1);
            } else {
                stats.setDeliveryOrders(stats.getDeliveryOrders() + 1);
            }
            for (int i = 0; i < SHOWN_STATUSES.length; i++) {
                if (SHOWN_STATUSES[i].name().equals(order.getOrderStatus())) {
                    perStatus[i]++;
                }
            }
        }
        stats.setOrders(orders.size());
        stats.setSales(sales);
        stats.setAverage(average(sales, stats.getCompletedOrders()));
        stats.setDeliveryPercent(percent(stats.getDeliveryOrders(), orders.size()));
        stats.setPickupPercent(percent(stats.getPickupOrders(), orders.size()));

        // ---- orders per status: always the same 5 (no «تم الاستلام»), even with 0 ----
        long maxStatus = 0;
        for (int i = 0; i < SHOWN_STATUSES.length; i++) {
            if (onStatusChart(SHOWN_STATUSES[i])) {
                maxStatus = Math.max(maxStatus, perStatus[i]);
            }
        }
        for (int i = 0; i < SHOWN_STATUSES.length; i++) {
            OrderStatus status = SHOWN_STATUSES[i];
            if (!onStatusChart(status)) {
                continue;
            }
            BarItem bar = new BarItem(status.name(), status.filterLabel(), perStatus[i]); // READY -> «جاهز»
            bar.setPercent(percent(perStatus[i], maxStatus));
            overview.getStatusBars().add(bar);
        }

        // ---- last 7 days ----
        overview.setWeekBars(lastSevenDays(orders));
        long week = 0;
        for (BarItem day : overview.getWeekBars()) {
            week += day.getValue();
        }
        stats.setWeekOrders(week);

        // ---- products ending soon: the 5 with the fewest hours left ----
        soonProducts.sort((a, b) -> Long.compare(a.getHoursLeft(), b.getHoursLeft()));
        for (int i = 0; i < soonProducts.size() && i < 5; i++) {
            overview.getEndingSoon().add(toProductRow(soonProducts.get(i)));
        }

        // ---- the 6 newest orders (highest id first) ----
        List<Order> newest = new ArrayList<>(orders);
        newest.sort((a, b) -> Long.compare(b.getId(), a.getId()));
        for (int i = 0; i < newest.size() && i < 6; i++) {
            overview.getLatestOrders().add(toOrderRow(newest.get(i)));
        }

        // ---- the 5 best stores by sales ----
        List<AdminSellerRow> storeRows = new ArrayList<>();
        for (SellerProfile store : stores) {
            storeRows.add(toSellerRow(store, totals));
        }
        sortSellers(storeRows, "sales");
        for (int i = 0; i < storeRows.size() && i < 5; i++) {
            overview.getTopSellers().add(storeRows.get(i));
        }

        // ---- the 5 newest accounts ----
        for (int i = 0; i < people.size() && i < 5; i++) {
            overview.getLatestUsers().add(toUserRow(people.get(i), totals));
        }

        // ---- products on show per category ----
        long maxCategory = 0;
        for (Category category : categoryRepository.findAllByOrderByNameAsc()) {
            long count = countOf(onShowPerCategory, category.getId());
            overview.getCategoryBars().add(new BarItem(null, category.getName(), count));
            maxCategory = Math.max(maxCategory, count);
        }
        for (BarItem bar : overview.getCategoryBars()) {
            bar.setPercent(percent(bar.getValue(), maxCategory));
        }

        // ---- stores per city (most first) ----
        long maxCity = 0;
        for (String city : storesPerCity.keySet()) {
            long count = storesPerCity.get(city);
            overview.getCityBars().add(new BarItem(null, city, count));
            maxCity = Math.max(maxCity, count);
        }
        overview.getCityBars().sort((a, b) -> {
            if (a.getValue() != b.getValue()) {
                return Long.compare(b.getValue(), a.getValue());
            }
            return a.getLabel().compareTo(b.getLabel());
        });
        for (BarItem bar : overview.getCityBars()) {
            bar.setPercent(percent(bar.getValue(), maxCity));
        }

        overview.setStats(stats);
        return overview;
    }

    /**
     * 7 bars: the 6 days before today and today (last). Each bar: number of orders of that day,
     * the value of those orders without the cancelled ones, the weekday and the day number.
     */
    private List<BarItem> lastSevenDays(List<Order> orders) {
        List<BarItem> bars = new ArrayList<>();
        LocalDate today = LocalDate.now();
        long max = 0;
        for (int back = 6; back >= 0; back--) {
            LocalDate day = today.minusDays(back);
            BarItem bar = new BarItem();
            bar.setLabel(day.getDayOfWeek().getDisplayName(TextStyle.FULL, ARABIC));
            bar.setLabelEn(day.getDayOfWeek().getDisplayName(TextStyle.SHORT, Locale.ENGLISH));
            bar.setExtra(String.valueOf(day.getDayOfMonth()));
            bar.setHighlight(back == 0);
            long count = 0;
            BigDecimal money = BigDecimal.ZERO;
            for (Order order : orders) {
                if (order.getCreatedAt() != null && order.getCreatedAt().toLocalDate().equals(day)) {
                    count++;
                    if (!isCancelled(order)) {
                        money = money.add(totalOf(order));
                    }
                }
            }
            bar.setValue(count);
            bar.setMoney(money);
            max = Math.max(max, count);
            bars.add(bar);
        }
        for (BarItem bar : bars) {
            bar.setPercent(percent(bar.getValue(), max));
        }
        return bars;
    }

    /* =====================================================================
       Users (/admin/users and /admin/users/{id})
       ===================================================================== */

    /** All buyer and seller accounts (newest first) that match the search (name, e-mail, phone, store name). */
    public List<AdminUserRow> searchUsers(String query) {
        Totals totals = countEverything(loadShownOrders());
        String q = query == null ? "" : query.trim().toLowerCase(Locale.ROOT);
        List<AdminUserRow> rows = new ArrayList<>();
        for (User user : loadPeople()) {
            AdminUserRow row = toUserRow(user, totals);
            if (q.isEmpty() || matches(row.getFullName(), q) || matches(row.getEmail(), q)
                    || matches(row.getPhone(), q) || matches(row.getStoreName(), q)) {
                rows.add(row);
            }
        }
        return rows;
    }

    /** How many rows have this role ("all" counts every row). */
    public long countRole(List<AdminUserRow> rows, String role) {
        if ("all".equals(role)) {
            return rows.size();
        }
        long count = 0;
        for (AdminUserRow row : rows) {
            if (role.equals(row.getRole())) {
                count++;
            }
        }
        return count;
    }

    /** Only the rows with this role ("all" keeps every row). */
    public List<AdminUserRow> filterRole(List<AdminUserRow> rows, String role) {
        if ("all".equals(role)) {
            return rows;
        }
        List<AdminUserRow> result = new ArrayList<>();
        for (AdminUserRow row : rows) {
            if (role.equals(row.getRole())) {
                result.add(row);
            }
        }
        return result;
    }

    /** One buyer or seller account, or null when it doesn't exist or is an admin. */
    public AdminUserRow getUser(Long id) {
        Optional<User> found = userRepository.findById(id);
        if (!found.isPresent()) {
            return null;
        }
        User user = found.get();
        if (!UserService.ROLE_BUYER.equals(user.getRole()) && !UserService.ROLE_SELLER.equals(user.getRole())) {
            return null; // admins (and anything else) are not shown
        }
        return toUserRow(user, countEverything(loadShownOrders()));
    }

    /** The saved addresses of a user (oldest first). */
    public List<AdminAddressRow> getAddresses(Long userId) {
        List<AdminAddressRow> rows = new ArrayList<>();
        for (Address address : addressRepository.findByUserIdOrderByIdAsc(userId)) {
            rows.add(new AdminAddressRow(address.getCity(), address.getStreet(), address.getDetails(),
                    address.isDefault()));
        }
        return rows;
    }

    /** The orders this user placed as a customer, newest first (buyers, and sellers who bought something). */
    public List<AdminOrderRow> getPurchases(Long userId) {
        return toOrderRows(onlyShown(orderRepository.findByCustomerIdOrderByCreatedAtDesc(userId)));
    }

    /* =====================================================================
       Sellers (/admin/sellers and /admin/sellers/{id})
       ===================================================================== */

    /** All stores that match the search (store or owner name) and the city ("" = every city). */
    public List<AdminSellerRow> searchSellers(String query, String city) {
        Totals totals = countEverything(loadShownOrders());
        String q = query == null ? "" : query.trim().toLowerCase(Locale.ROOT);
        List<AdminSellerRow> rows = new ArrayList<>();
        for (SellerProfile store : sellerProfileRepository.findAll()) {
            AdminSellerRow row = toSellerRow(store, totals);
            boolean textOk = q.isEmpty() || matches(row.getBusinessName(), q) || matches(row.getOwnerName(), q);
            boolean cityOk = city == null || city.isEmpty()
                    || (row.getCity() != null && row.getCity().trim().equals(city));
            if (textOk && cityOk) {
                rows.add(row);
            }
        }
        return rows;
    }

    /** How many stores have this type ("all" counts every row). */
    public long countType(List<AdminSellerRow> rows, String type) {
        if ("all".equals(type)) {
            return rows.size();
        }
        long count = 0;
        for (AdminSellerRow row : rows) {
            if (type.equals(row.getSellerType())) {
                count++;
            }
        }
        return count;
    }

    /** Only the stores of this type ("all" keeps every row). */
    public List<AdminSellerRow> filterType(List<AdminSellerRow> rows, String type) {
        if ("all".equals(type)) {
            return rows;
        }
        List<AdminSellerRow> result = new ArrayList<>();
        for (AdminSellerRow row : rows) {
            if (type.equals(row.getSellerType())) {
                result.add(row);
            }
        }
        return result;
    }

    /** Sorts the stores: "sales" (highest first), "products" (most on show) or "orders" (most received). */
    public void sortSellers(List<AdminSellerRow> rows, String sort) {
        rows.sort((a, b) -> {
            int result;
            if ("sales".equals(sort)) {
                result = b.getSales().compareTo(a.getSales());
            } else if ("products".equals(sort)) {
                result = Long.compare(b.getProductsOnShow(), a.getProductsOnShow());
            } else {
                result = Long.compare(b.getOrderCount(), a.getOrderCount());
            }
            if (result == 0) {
                result = Long.compare(b.getOrderCount(), a.getOrderCount());
            }
            if (result == 0) {
                result = Long.compare(a.getId(), b.getId());
            }
            return result;
        });
    }

    /** The cities that have at least one store, A–Z, for the city select. */
    public List<String> getSellerCities() {
        List<String> cities = new ArrayList<>();
        for (SellerProfile store : sellerProfileRepository.findAll()) {
            String city = store.getCity();
            if (city != null && !city.isBlank() && !cities.contains(city.trim())) {
                cities.add(city.trim());
            }
        }
        Collections.sort(cities);
        return cities;
    }

    /** One store with its numbers, or null when it doesn't exist. */
    public AdminSellerRow getStore(Long storeId) {
        Optional<SellerProfile> found = sellerProfileRepository.findById(storeId);
        if (!found.isPresent()) {
            return null;
        }
        return toSellerRow(found.get(), countEverything(loadShownOrders()));
    }

    /** The store itself (used to open its health certificate), or null when it doesn't exist. */
    public SellerProfile getStoreProfile(Long storeId) {
        Optional<SellerProfile> found = sellerProfileRepository.findById(storeId);
        if (!found.isPresent()) {
            return null;
        }
        return found.get();
    }

    /** The orders this store received, newest first. */
    public List<AdminOrderRow> getStoreOrders(Long storeId) {
        return toOrderRows(onlyShown(orderRepository.findAllForSeller(storeId)));
    }

    /** The store's orders per status: only the statuses that have orders, in the usual order (no «تم الاستلام»). */
    public List<BarItem> getStoreStatusBars(Long storeId) {
        List<Order> orders = onlyShown(orderRepository.findAllForSeller(storeId));
        List<BarItem> bars = new ArrayList<>();
        long max = 0;
        for (OrderStatus status : SHOWN_STATUSES) {
            if (!onStatusChart(status)) {
                continue;
            }
            long count = 0;
            for (Order order : orders) {
                if (status.name().equals(order.getOrderStatus())) {
                    count++;
                }
            }
            if (count > 0) {
                bars.add(new BarItem(status.name(), status.filterLabel(), count));
                max = Math.max(max, count);
            }
        }
        for (BarItem bar : bars) {
            bar.setPercent(percent(bar.getValue(), max));
        }
        return bars;
    }

    /** ALL products of the store: on show first, then waiting cleanup, then archived (newest first in each). */
    public List<AdminProductRow> getStoreProducts(Long storeId) {
        List<AdminProductRow> onShow = new ArrayList<>();
        List<AdminProductRow> waiting = new ArrayList<>();
        List<AdminProductRow> archived = new ArrayList<>();
        for (Product product : productRepository.findBySellerIdOrderByIdDesc(storeId)) {
            AdminProductRow row = toProductRow(product);
            if ("archived".equals(row.getLifeState())) {
                archived.add(row);
            } else if ("waiting".equals(row.getLifeState())) {
                waiting.add(row);
            } else {
                onShow.add(row);
            }
        }
        List<AdminProductRow> all = new ArrayList<>();
        all.addAll(onShow);
        all.addAll(waiting);
        all.addAll(archived);
        return all;
    }

    /* =====================================================================
       Products list (/admin/products)
       ===================================================================== */

    /**
     * True when the product is in this state (the definitions at the top):
     * "onshow" on show, "soon" ending soon, "waiting" waiting cleanup, "archived" archived, "all" every product.
     */
    private boolean inState(Product product, String state) {
        if ("onshow".equals(state)) {
            return isOnShow(product);
        }
        if ("soon".equals(state)) {
            return isEndingSoon(product);
        }
        if ("waiting".equals(state)) {
            return isWaiting(product);
        }
        if ("archived".equals(state)) {
            return product.isArchived();
        }
        return true;
    }

    /**
     * The products that match the search (product or store name), the stock choice ("all" | "available" |
     * "unavailable"), the category and the store (null = any). The state is NOT checked here.
     */
    private List<Product> findProducts(String query, String stock, Long categoryId, Long storeId) {
        String q = query == null ? "" : query.trim().toLowerCase(Locale.ROOT);
        List<Product> result = new ArrayList<>();
        for (Product product : productRepository.findAll()) {
            String storeName = null;
            if (product.getSeller() != null) {
                storeName = product.getSeller().getBusinessName();
            }
            if (!q.isEmpty() && !matches(product.getName(), q) && !matches(storeName, q)) {
                continue;
            }
            if ("available".equals(stock) && !isAvailable(product)) {
                continue;
            }
            if ("unavailable".equals(stock) && isAvailable(product)) {
                continue;
            }
            if (categoryId != null) {
                if (product.getCategory() == null || !categoryId.equals(product.getCategory().getId())) {
                    continue;
                }
            }
            if (storeId != null) {
                if (product.getSeller() == null || !storeId.equals(product.getSeller().getId())) {
                    continue;
                }
            }
            result.add(product);
        }
        return result;
    }

    /**
     * How many products are in each state ("all", "onshow", "soon", "waiting", "archived"),
     * counting only the products that match the other filters. With no filters these are the 4 boxes on top.
     */
    public Map<String, Long> countProductStates(String query, String stock, Long categoryId, Long storeId) {
        Map<String, Long> counts = new HashMap<>();
        for (String state : PRODUCT_STATES) {
            counts.put(state, 0L);
        }
        for (Product product : findProducts(query, stock, categoryId, storeId)) {
            for (String state : PRODUCT_STATES) {
                if (inState(product, state)) {
                    counts.put(state, counts.get(state) + 1);
                }
            }
        }
        return counts;
    }

    /**
     * The products of the list: all filters, then sorted.
     * sort: "newest" (highest id first), "ending" (fewest hours left first; products without a lifetime,
     * expired and archived ones last), "price" (cheapest first) or "store" (store name A–Z).
     */
    public List<AdminProductRow> searchProducts(String query, String state, String stock, Long categoryId,
                                                Long storeId, String sort) {
        List<Product> found = new ArrayList<>();
        for (Product product : findProducts(query, stock, categoryId, storeId)) {
            if (inState(product, state)) {
                found.add(product);
            }
        }
        found.sort((a, b) -> {
            int result = 0;
            if ("ending".equals(sort)) {
                result = Long.compare(endingKey(a), endingKey(b));
            } else if ("price".equals(sort)) {
                result = moneyOrZero(a.getPrice()).compareTo(moneyOrZero(b.getPrice()));
            } else if ("store".equals(sort)) {
                result = storeNameOf(a).compareToIgnoreCase(storeNameOf(b));
            }
            if (result == 0) {
                result = Long.compare(b.getId(), a.getId()); // then the newest first
            }
            return result;
        });
        List<AdminProductRow> rows = new ArrayList<>();
        for (Product product : found) {
            rows.add(toProductRow(product));
        }
        return rows;
    }

    /** For «الأقرب للانتهاء»: the hours left of a product on show with a lifetime, otherwise a very big number (last). */
    private long endingKey(Product product) {
        if (isOnShow(product) && product.getHoursLeft() != null) {
            return product.getHoursLeft();
        }
        return Long.MAX_VALUE;
    }

    /** The amount, or 0 when empty. */
    private BigDecimal moneyOrZero(BigDecimal amount) {
        if (amount == null) {
            return BigDecimal.ZERO;
        }
        return amount;
    }

    /** The product's store name, or "" when unknown. */
    private String storeNameOf(Product product) {
        if (product.getSeller() == null || product.getSeller().getBusinessName() == null) {
            return "";
        }
        return product.getSeller().getBusinessName();
    }

    /** All categories (id -> name, A–Z) for the category select. */
    public Map<Long, String> getCategoryChoices() {
        Map<Long, String> choices = new LinkedHashMap<>();
        for (Category category : categoryRepository.findAllByOrderByNameAsc()) {
            choices.put(category.getId(), category.getName());
        }
        return choices;
    }

    /** All stores (SellerProfile id -> business name, A–Z) for the store select. */
    public Map<Long, String> getStoreChoices() {
        List<SellerProfile> stores = new ArrayList<>(sellerProfileRepository.findAll());
        stores.sort((a, b) -> {
            String nameA = a.getBusinessName() == null ? "" : a.getBusinessName();
            String nameB = b.getBusinessName() == null ? "" : b.getBusinessName();
            return nameA.compareToIgnoreCase(nameB);
        });
        Map<Long, String> choices = new LinkedHashMap<>();
        for (SellerProfile store : stores) {
            choices.put(store.getId(), store.getBusinessName());
        }
        return choices;
    }

    /* =====================================================================
       Orders list (/admin/orders)
       ===================================================================== */

    /**
     * True when the order was placed in this period. "today" = since 00:00 today,
     * "7days" = today and the 6 days before, "30days" = today and the 29 days before, "all" = any time.
     */
    private boolean inPeriod(Order order, String period) {
        if ("all".equals(period)) {
            return true;
        }
        if (order.getCreatedAt() == null) {
            return false;
        }
        LocalDate day = order.getCreatedAt().toLocalDate();
        LocalDate today = LocalDate.now();
        if ("today".equals(period)) {
            return day.equals(today);
        }
        if ("7days".equals(period)) {
            return !day.isBefore(today.minusDays(6));
        }
        if ("30days".equals(period)) {
            return !day.isBefore(today.minusDays(29));
        }
        return true;
    }

    /** The text as a number, or null when it isn't one. */
    private Long toNumber(String text) {
        try {
            return Long.valueOf(text);
        } catch (NumberFormatException e) {
            return null;
        }
    }

    /**
     * True when the order matches the search (q is already lower case).
     * "#12" = only order number 12. "12" = order number 12, or a recipient phone that contains 12.
     * Other text = part of the buyer name, the store name or the recipient phone.
     */
    private boolean orderMatches(Order order, String q) {
        if (q.isEmpty()) {
            return true;
        }
        if (q.startsWith("#")) {
            Long number = toNumber(q.substring(1).trim());
            return number != null && number.equals(order.getId());
        }
        Long number = toNumber(q);
        if (number != null && number.equals(order.getId())) {
            return true;
        }
        String buyerName = null;
        if (order.getCustomer() != null) {
            buyerName = order.getCustomer().getFullName();
        }
        String storeName = null;
        if (order.getSeller() != null) {
            storeName = order.getSeller().getBusinessName();
        }
        return matches(buyerName, q) || matches(storeName, q) || matches(order.getRecipientPhone(), q);
    }

    /** The shown orders that match the search, the method ("all" | "DELIVERY" | "PICKUP") and the period. */
    private List<Order> findOrders(String query, String method, String period) {
        String q = query == null ? "" : query.trim().toLowerCase(Locale.ROOT);
        List<Order> result = new ArrayList<>();
        for (Order order : loadShownOrders()) {
            if ("DELIVERY".equals(method) && order.isPickup()) {
                continue;
            }
            if ("PICKUP".equals(method) && !order.isPickup()) {
                continue;
            }
            if (!inPeriod(order, period) || !orderMatches(order, q)) {
                continue;
            }
            result.add(order);
        }
        return result;
    }

    /** How many orders have each of the 6 statuses (+ "all"), counting only the orders that match the other filters. */
    public Map<String, Long> countOrderStatuses(String query, String method, String period) {
        Map<String, Long> counts = new HashMap<>();
        counts.put("all", 0L);
        for (OrderStatus status : SHOWN_STATUSES) {
            counts.put(status.name(), 0L);
        }
        for (Order order : findOrders(query, method, period)) {
            counts.put("all", counts.get("all") + 1);
            counts.put(order.getOrderStatus(), counts.get(order.getOrderStatus()) + 1);
        }
        return counts;
    }

    /** The 4 boxes of the orders page for the chosen search, method and period: orders, active, completed, sales. */
    public AdminStats orderTotals(String query, String method, String period) {
        AdminStats stats = new AdminStats();
        BigDecimal sales = BigDecimal.ZERO;
        List<Order> orders = findOrders(query, method, period);
        for (Order order : orders) {
            if (isActive(order)) {
                stats.setActiveOrders(stats.getActiveOrders() + 1);
            }
            if (isCompleted(order)) {
                stats.setCompletedOrders(stats.getCompletedOrders() + 1);
                sales = sales.add(totalOf(order));
            }
        }
        stats.setOrders(orders.size());
        stats.setSales(sales);
        return stats;
    }

    /**
     * The orders of the list: all filters, then sorted.
     * status: "all" or one of the 6. sort: "newest" (highest id first), "oldest" or "total" (highest first).
     */
    public List<AdminOrderRow> searchOrders(String query, String status, String method, String period, String sort) {
        List<Order> found = new ArrayList<>();
        for (Order order : findOrders(query, method, period)) {
            if ("all".equals(status) || status.equals(order.getOrderStatus())) {
                found.add(order);
            }
        }
        found.sort((a, b) -> {
            int result = 0;
            if ("oldest".equals(sort)) {
                result = Long.compare(a.getId(), b.getId());
            } else if ("total".equals(sort)) {
                result = totalOf(b).compareTo(totalOf(a));
            }
            if (result == 0) {
                result = Long.compare(b.getId(), a.getId()); // newest first
            }
            return result;
        });
        return toOrderRows(found);
    }

    /** Only the rows of the page described by info (20 at most). */
    public <T> List<T> pageOf(List<T> rows, AdminPageInfo info) {
        List<T> part = new ArrayList<>();
        for (int i = info.getFrom() - 1; i < info.getTo(); i++) {
            if (i >= 0) {
                part.add(rows.get(i));
            }
        }
        return part;
    }

    /* =====================================================================
       One order (/admin/orders/{id})
       ===================================================================== */

    /** One order with its buyer, store, delivery data and lines, or null when it doesn't exist or has an old status. */
    public AdminOrderDetail getOrderDetail(Long orderId) {
        Optional<Order> found = orderRepository.findById(orderId);
        if (!found.isPresent()) {
            return null;
        }
        Order order = found.get();
        if (!isShown(order)) {
            return null; // PENDING / ACCEPTED / REJECTED are never shown
        }

        AdminOrderDetail detail = new AdminOrderDetail();
        detail.setId(order.getId());
        detail.setDateAr(order.getCreatedAtText());
        if (order.getCreatedAt() != null) {
            detail.setDateEn(order.getCreatedAt().format(DATE_EN));
            detail.setTime(order.getCreatedAt().format(TIME));
        } else {
            detail.setDateEn("");
            detail.setTime("");
        }
        detail.setStatus(order.getOrderStatus());
        detail.setStatusLabel(order.getStatusLabel());
        detail.setPickup(order.isPickup());
        detail.setPayOnPickup(Order.CASH_ON_PICKUP.equals(order.getPaymentMethod()));
        detail.setTotal(totalOf(order));
        detail.setSteps(orderService.getTimeline(order)); // the same steps as the seller page; empty when cancelled

        User buyer = order.getCustomer();
        if (buyer != null) {
            detail.setBuyerId(buyer.getId());
            detail.setBuyerName(buyer.getFullName());
            detail.setBuyerEmail(buyer.getEmail());
            detail.setBuyerPhone(buyer.getPhone());
        }

        detail.setRecipientName(order.getRecipientName());
        detail.setRecipientPhone(order.getRecipientPhone());
        detail.setDeliveryCity(order.getDeliveryCity());
        detail.setDeliveryStreet(order.getDeliveryStreet());
        detail.setDeliveryDetails(order.getDeliveryDetails());
        detail.setDeliveryInstructions(order.getDeliveryInstructions());

        SellerProfile store = null;
        for (OrderItem item : order.getOrderItems()) {
            AdminOrderItemRow line = new AdminOrderItemRow();
            Product product = item.getProduct();
            if (product == null) {
                line.setDeleted(true);
            } else {
                line.setName(product.getName());
                line.setArchived(product.isArchived());
                if (store == null) {
                    store = product.getSeller();
                }
            }
            line.setQuantity(item.getQuantity());
            line.setUnitPrice(item.getUnitPrice());     // saved price, not today's price
            line.setSubtotal(item.getSubtotal());
            detail.getItems().add(line);
        }
        if (store != null) {
            detail.setStoreId(store.getId());
            detail.setStoreName(store.getBusinessName());
            detail.setStoreCity(store.getCity());
            detail.setStoreAddress(store.getAddress());
            if (store.getUser() != null) {
                detail.setOwnerName(store.getUser().getFullName());
                detail.setOwnerPhone(store.getUser().getPhone());
            }
        }
        return detail;
    }
}
