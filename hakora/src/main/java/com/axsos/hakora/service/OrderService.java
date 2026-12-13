package com.axsos.hakora.service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import com.axsos.hakora.dto.OrderLive;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.axsos.hakora.dto.CartItem;
import com.axsos.hakora.dto.CheckoutForm;
import com.axsos.hakora.dto.OrderAction;
import com.axsos.hakora.dto.OrderStep;
import com.axsos.hakora.model.Address;
import com.axsos.hakora.model.Order;
import com.axsos.hakora.model.OrderItem;
import com.axsos.hakora.model.OrderStatus;
import com.axsos.hakora.model.Product;
import com.axsos.hakora.model.SellerProfile;
import com.axsos.hakora.model.User;
import com.axsos.hakora.repository.OrderRepository;
import com.axsos.hakora.repository.ProductRepository;
import com.axsos.hakora.repository.NotificationRepository;

@Service
public class OrderService {

   private static final OrderStatus[] DELIVERY_STEPS = { OrderStatus.PREPARING, OrderStatus.READY,
            OrderStatus.OUT_FOR_DELIVERY, OrderStatus.DELIVERED };
    private static final OrderStatus[] PICKUP_STEPS = { OrderStatus.PREPARING, OrderStatus.READY,
            OrderStatus.PICKED_UP };

    private final OrderRepository orderRepository;
    private final ProductRepository productRepository;
    private final CheckoutService checkoutService;
    private final AddressService addressService;
    private final NotificationService notificationService;

   public OrderService(OrderRepository orderRepository,
                    ProductRepository productRepository,
                    CheckoutService checkoutService,
                    AddressService addressService,
                    NotificationService notificationService) {

    this.orderRepository = orderRepository;
    this.productRepository = productRepository;
    this.checkoutService = checkoutService;
    this.addressService = addressService;
    this.notificationService = notificationService;
}

    /* ======================= Checkout: placing the orders ======================= */

    /**
     * «تأكيد الطلب»: turns the cart into one order per seller.
     *
     * Everything is checked AGAIN here, with fresh data, because things may have changed since the
     * buyer opened the review page (the seller changed the stock or the methods, an address was deleted…):
     *   - every product still exists, is for sale («متوفر») and has enough stock;
     *   - every seller still offers the chosen method, and the payment fits that method;
     *   - for delivery, the address still exists and belongs to this buyer.
     * Prices are taken from PRODUCT.price now – never from the session or the browser.
     *
     * Then, per seller: one ORDERS row (PENDING, total, method, payment, address or null, the delivery
     * snapshot and the recipient from the account) with its ORDER_ITEMs (unit_price, subtotal),
     * and every product's stock goes down by the ordered quantity.
     *
     * Why ONE @Transactional method: all orders, items and stock changes are saved together or not at all.
     * Any problem throws OrderPlacementException, Spring rolls everything back, and the database
     * looks exactly as before (no half-placed orders, no lost stock). The products are read with a row
     * lock (findByIdForUpdate), so two buyers can't both buy the last pieces.
     *
     * The cart and the checkout data are NOT touched here: the controller clears them only after
     * this method returned without an error.
     *
     * @param buyer the signed-in buyer (loaded from the database)
     * @param cart  the session cart (product id + quantity)
     * @param form  the checkout choices saved in steps ٢ and ٣
     * @return the ids of the new orders, in the order of the sellers in the cart
     * @throws OrderPlacementException with the message for the buyer when something is not valid any more
     */
    @Transactional
    public List<Long> placeOrders(User buyer, List<CartItem> cart, CheckoutForm form) {
        if (cart.isEmpty()) {
            throw new OrderPlacementException("سلتك فارغة. أضف منتجات قبل إتمام الشراء.");
        }

        // sellerId -> the new order of that seller (LinkedHashMap keeps the order of the cart)
        Map<Long, Order> ordersBySeller = new LinkedHashMap<>();

        for (CartItem item : cart) {
            // 1) The product, fresh and locked.
            Optional<Product> found = productRepository.findByIdForUpdate(item.getProductId());
            if (!found.isPresent()) {
                throw new OrderPlacementException("أحد المنتجات في سلتك لم يعد موجوداً.");
            }
            Product product = found.get();
            if (!product.isAvailability() || product.isExpired() || product.getPrice() == null || product.getPrice().signum() <= 0) {
                throw new OrderPlacementException("لم يعد «" + product.getName() + "» معروضاً للبيع.");
            }
            int quantity = item.getQuantity();
            if (quantity < 1) {
                throw new OrderPlacementException("الكمية يجب أن تكون 1 على الأقل.");
            }
            if (product.getQuantity() != null && product.getQuantity() < quantity) {
                if (product.getQuantity() <= 0) {
                    throw new OrderPlacementException("نفدت كمية «" + product.getName() + "» حالياً.");
                }
                throw new OrderPlacementException("الكمية المتوفرة من «" + product.getName() + "» الآن "
                        + product.getQuantity() + " فقط.");
            }

            // 2) The order of this product's seller (created for the seller's first product).
            SellerProfile seller = product.getSeller();
            // A seller can buy from other sellers, but never from their own store.
            // Checked again here, because the cart could have been changed since "add to cart".
            if (seller != null && seller.getUser() != null && seller.getUser().getId().equals(buyer.getId())) {
                throw new OrderPlacementException(CartService.OWN_PRODUCT_ERROR);
            }
            Order order = ordersBySeller.get(seller.getId());
            if (order == null) {
                order = newOrder(buyer, seller, form);
                ordersBySeller.put(seller.getId(), order);
            }

            // 3) The item, with the price of now.
            BigDecimal unitPrice = product.getPrice();
            BigDecimal subtotal = unitPrice.multiply(BigDecimal.valueOf(quantity));
            OrderItem orderItem = new OrderItem(quantity, unitPrice, subtotal);
            orderItem.setProduct(product);
            orderItem.setOrder(order);
            order.getOrderItems().add(orderItem);
            order.setTotalPrice(order.getTotalPrice().add(subtotal));

            // 4) Take the quantity out of the stock (an empty quantity = the seller doesn't track stock).
           if (product.getQuantity() != null) {
    int previousQuantity = product.getQuantity();

    product.setQuantity(previousQuantity - quantity);
    productRepository.save(product);

    // Notify only when stock changes from a positive number to zero.
    if (previousQuantity > 0 && product.getQuantity() == 0) {
        notificationService.notifyOutOfStock(product);
    }
}
        }

        // 5) Save the orders (their items are saved with them: cascade = ALL).
        List<Long> ids = new ArrayList<>();
        for (Order order : ordersBySeller.values()) {
            Order saved = orderRepository.save(order);

            notificationService.notifyNewOrder(saved);

            ids.add(saved.getId());
        }
        return ids;
    }

    /**
     * The confirmation page's orders: the ids saved in the session after placing, but ONLY the
     * orders that belong to this buyer (any other id is skipped). Same order as the ids.
     */
    @Transactional(readOnly = true)
    public List<Order> getPlacedOrders(List<Long> orderIds, Long buyerId) {
        List<Order> orders = new ArrayList<>();
        for (Long orderId : orderIds) {
            Order order = getBuyerOrder(orderId, buyerId);
            if (order != null) {
                orders.add(order);
            }
        }
        return orders;
    }

    /**
     * A new, empty order for this seller, after checking the seller's method and payment again.
     * Delivery: the address must still be the buyer's own; its city / street / details are COPIED
     * into the order, so editing or deleting the address later never changes this order.
     */
    private Order newOrder(User buyer, SellerProfile seller, CheckoutForm form) {
        String method = form.getMethod(seller.getId());
        if (method == null || !checkoutService.isOffered(seller, method)) {
            String way = Order.PICKUP.equals(method) ? "الاستلام" : "التوصيل";
            if (method == null) {
                throw new OrderPlacementException("اختر التوصيل أو الاستلام لطلب " + seller.getBusinessName() + ".");
            }
            throw new OrderPlacementException(seller.getBusinessName() + " لم يعد يوفّر " + way + ".");
        }
        String payment = checkoutService.paymentFor(method);
        if (!payment.equals(form.getPayments().get(seller.getId()))) {
            throw new OrderPlacementException("أكّد طريقة الدفع لطلب " + seller.getBusinessName() + ".");
        }

        Order order = new Order();
        order.setCustomer(buyer);
        order.setOrderStatus(OrderStatus.PREPARING.name());   // no accept / reject: the seller starts preparing at once        order.setFulfillmentMethod(method);
        order.setPaymentMethod(payment);
        order.setTotalPrice(BigDecimal.ZERO);
        order.setRecipientName(buyer.getFullName());
        order.setRecipientPhone(buyer.getPhone());

        if (Order.DELIVERY.equals(method)) {
            Address address = form.getAddressId() == null ? null
                    : addressService.getAddress(form.getAddressId(), buyer.getId());
            if (address == null) {
                throw new OrderPlacementException("عنوان التوصيل لم يعد موجوداً في عناوينك. اختر عنواناً آخر.");
            }
            order.setAddress(address);
            order.setDeliveryCity(address.getCity());
            order.setDeliveryStreet(address.getStreet());
            order.setDeliveryDetails(address.getDetails());
            order.setDeliveryInstructions(form.getInstructions());
        }
        // Pickup: no address (address_id stays null) and no delivery snapshot.
        return order;
    }

    /* ======================= Buyer ======================= */

    /** All orders of this buyer, newest first. */
    @Transactional(readOnly = true)
    public List<Order> getBuyerOrders(Long buyerId) {
        return orderRepository.findByCustomerIdOrderByCreatedAtDesc(buyerId);
    }

    /**
     * The status chosen in the «الحالة:» filter, e.g. "PENDING".
     * Returns null for «كل الحالات» (empty value) or for a value that is not a status.
     */
    public OrderStatus parseStatus(String value) {
        if (value == null) {
            return null;
        }
        for (OrderStatus status : OrderStatus.values()) {
            if (status.name().equals(value)) {
                return status;
            }
        }
        return null;
    }

    /** Keeps only the orders with this status (null keeps everything). The order of the list stays the same. */
    public List<Order> filterByStatus(List<Order> orders, OrderStatus status) {
        if (status == null) {
            return orders;
        }
        List<Order> result = new ArrayList<>();
        for (Order order : orders) {
            if (order.getStatus() == status) {
                result.add(order);
            }
        }
        return result;
    }

    /** The order if it exists AND belongs to this buyer, otherwise null. */
    @Transactional(readOnly = true)
    public Order getBuyerOrder(Long orderId, Long buyerId) {
        Optional<Order> found = orderRepository.findById(orderId);
        if (found.isPresent() && found.get().getCustomer().getId().equals(buyerId)) {
            return found.get();
        }
        return null;
    }

    /**
     * Buyer cancels an order. Allowed only while PENDING (the seller has not accepted it yet).
     *
     * The order is read again from the database here, so the owner and the status are checked
     * at the moment of cancelling, not when the page was opened. If the seller accepted or
     * rejected the order meanwhile (an old page), nothing changes and the buyer gets a message.
     *
     * Why the stock goes back: checkout took the ordered quantities out of the products.
     * A cancelled order will never be prepared, so other buyers must be able to buy them again.
     *
     * Why one @Transactional method: the status change and the stock return are saved together.
     * If anything fails in the middle, both are rolled back, so we never get a cancelled order
     * with lost stock, or stock returned for an order that is still active.
     *
     * @return null when it worked, otherwise an error message
     */
    @Transactional
    public String cancelByBuyer(Long orderId, Long buyerId) {
        Order order = getBuyerOrder(orderId, buyerId);
        if (order == null) {
            return "لم نجد هذا الطلب.";
        }
        if (!order.isCancellableByBuyer()) {
            return "لم يعد بالإمكان إلغاء هذا الطلب، فحالته الآن «" + order.getStatusLabel() + "».";
        }
        order.setOrderStatus(OrderStatus.CANCELLED.name());
        restoreStock(order);
        orderRepository.save(order);
        return null;
    }

    /* ======================= Timeline ======================= */

    /**
     * Steps for the status timeline: 6 for delivery, 5 for pickup.
     * Empty for rejected / cancelled orders (the page shows a message instead).
     */

        /* ======================= Live status (AJAX) ======================= */

    /**
     * The current status of this buyer's orders with these ids (what order-live.js asks for).
     * Only the buyer's own orders are looked at, so any other id is simply skipped.
     */
    @Transactional(readOnly = true)
    public List<OrderLive> getLiveOrders(Long buyerId, List<Long> ids) {
        List<OrderLive> result = new ArrayList<>();
        for (Order order : getBuyerOrders(buyerId)) {
            if (ids.contains(order.getId())) {
                result.add(new OrderLive(order.getId(), order.getOrderStatus(), order.getStatusLabel(),
                        order.getStatusGroup(), order.isCancellableByBuyer(), getBuyerTimeline(order)));
            }
        }
        return result;
    }
    public List<OrderStep> getTimeline(Order order) {
        List<OrderStep> steps = new ArrayList<>();
        if (order.getStatusGroup().equals("cancelled")) {
            return steps;
        }
        OrderStatus[] flow = order.isPickup() ? PICKUP_STEPS : DELIVERY_STEPS;
        int currentIndex = 0;
        for (int i = 0; i < flow.length; i++) {
            if (flow[i] == order.getStatus()) {
                currentIndex = i;
            }
        }
        for (int i = 0; i < flow.length; i++) {
            String label = flow[i].label(order.isPickup());
            steps.add(new OrderStep(i + 1, label, i < currentIndex, i == currentIndex));
        }
        return steps;
    }

    /**
     * Timeline on the buyer's «مراحل الطلب»: the same steps as getTimeline().
     * A rejected or cancelled order shows its first step (it was sent) and then a red final step.
     * We don't store the history of statuses, so we can't show at which later step it stopped.
     */
    public List<OrderStep> getBuyerTimeline(Order order) {
        if (!order.getStatusGroup().equals("cancelled")) {
            return getTimeline(order);
        }
        List<OrderStep> steps = new ArrayList<>();
        steps.add(new OrderStep(1, OrderStatus.PREPARING.label(order.isPickup()), true, false));
        steps.add(new OrderStep(2, order.getStatusLabel(), false, true, true));
        return steps;
    }

    /* ======================= Seller ======================= */

    /** Orders that contain this seller's products, newest first. */
    @Transactional(readOnly = true)
    public List<Order> getSellerOrders(Long sellerId) {
        return orderRepository.findAllForSeller(sellerId);
    }

    /** The order if it exists AND is one of this seller's, otherwise null. */
    @Transactional(readOnly = true)
    public Order getSellerOrder(Long orderId, Long sellerId) {
        Optional<Order> found = orderRepository.findById(orderId);
        if (found.isPresent() && found.get().getSeller() != null
                && found.get().getSeller().getId().equals(sellerId)) {
            return found.get();
        }
        return null;
    }

   /** Orders being prepared, which the seller still has to finish (the menu badge). */
    @Transactional(readOnly = true)
    public long countPending(Long sellerId) {
        return orderRepository.countBySellerAndStatus(sellerId, OrderStatus.PREPARING.name());
    }

    /** Keeps one group of the seller's orders: "new", "progress", "done" or "closed" ("all" keeps everything). */
    public List<Order> filterForSeller(List<Order> orders, String filter) {
        if (filter == null || filter.equals("all")) {
            return orders;
        }
        List<Order> result = new ArrayList<>();
        for (Order order : orders) {
            OrderStatus s = order.getStatus();
            boolean keep;
            switch (filter) {
                case "new":        // being prepared: the seller's work to do
                    keep = s == OrderStatus.PREPARING;
                    break;
                case "progress":   // ready, or on the way
                    keep = s == OrderStatus.READY || s == OrderStatus.OUT_FOR_DELIVERY;
                    break;
                case "done":
                    keep = order.getStatusGroup().equals("done");
                    break;
                default: // closed = rejected + cancelled
                    keep = order.getStatusGroup().equals("cancelled");
            }
            if (keep) {
                result.add(order);
            }
        }
        return result;
    }

    public int countForSeller(List<Order> orders, String filter) {
        return filterForSeller(orders, filter).size();
    }

        /** The button the seller sees for this order (empty when there is nothing more to do). */
    public List<OrderAction> getSellerActions(Order order) {
        List<OrderAction> actions = new ArrayList<>();
        boolean pickup = order.isPickup();
        switch (order.getStatus()) {
            case PREPARING:
                actions.add(new OrderAction(OrderStatus.READY, pickup ? "جاهز للاستلام" : "جاهز للتوصيل", false));
                break;
            case READY:
                if (pickup) {
                    actions.add(new OrderAction(OrderStatus.PICKED_UP, "تأكيد استلام المشتري", false));
                } else {
                    actions.add(new OrderAction(OrderStatus.OUT_FOR_DELIVERY, "خرج للتوصيل", false));
                }
                break;
            case OUT_FOR_DELIVERY:
                actions.add(new OrderAction(OrderStatus.DELIVERED, "تم التسليم", false));
                break;
            default:
                break; // DELIVERED, PICKED_UP, CANCELLED (and the old PENDING / ACCEPTED / REJECTED): nothing to do
        }
        return actions;
    }

    /**
     * The seller moves an order to a new status.
     * The order is read again from the database: "from" must still be its real status
     * (the buyer may have cancelled meanwhile) and "to" must be one of the allowed next steps.
     * Rejecting or cancelling puts the quantities back into the products' stock.
     *
     * @return null when it worked, otherwise an error message
     */
    @Transactional
    public String changeStatusBySeller(Long orderId, Long sellerId, String from, String to) {
        Order order = getSellerOrder(orderId, sellerId);
        if (order == null) {
            return "لم نجد هذا الطلب.";
        }
        if (!order.getOrderStatus().equals(from)) {
            return "تغيّرت حالة الطلب #" + orderId + " قبل لحظات (الحالة الآن: «" + order.getStatusLabel() + "»).";
        }
        OrderAction chosen = null;
        for (OrderAction action : getSellerActions(order)) {
            if (action.getName().equals(to)) {
                chosen = action;
            }
        }
        if (chosen == null) {
            return "لا يمكن نقل الطلب من «" + order.getStatusLabel() + "» إلى هذه الحالة.";
        }
        order.setOrderStatus(chosen.getName());
        if (chosen.getStatus() == OrderStatus.REJECTED || chosen.getStatus() == OrderStatus.CANCELLED) {
            restoreStock(order);
        }
        orderRepository.save(order);

        notificationService.notifyOrderStatusChanged(order);

        return null;
    }

    /** Puts the ordered quantities back into the products' stock (same as when the buyer cancels). */
    private void restoreStock(Order order) {
        for (OrderItem item : order.getOrderItems()) {
            Product product = item.getProduct();
            if (product.getQuantity() != null && item.getQuantity() != null) {
                product.setQuantity(product.getQuantity() + item.getQuantity());
                productRepository.save(product);
            }
        }
    }
}
