package com.axsos.hakora.service;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.axsos.hakora.dto.OrderAction;
import com.axsos.hakora.dto.OrderStep;
import com.axsos.hakora.model.Order;
import com.axsos.hakora.model.OrderItem;
import com.axsos.hakora.model.OrderStatus;
import com.axsos.hakora.model.Product;
import com.axsos.hakora.repository.OrderRepository;
import com.axsos.hakora.repository.ProductRepository;

@Service
public class OrderService {

    private static final OrderStatus[] DELIVERY_STEPS = { OrderStatus.PENDING, OrderStatus.ACCEPTED, OrderStatus.PREPARING,
            OrderStatus.READY, OrderStatus.OUT_FOR_DELIVERY, OrderStatus.DELIVERED };
    private static final OrderStatus[] PICKUP_STEPS = { OrderStatus.PENDING, OrderStatus.ACCEPTED, OrderStatus.PREPARING,
            OrderStatus.READY, OrderStatus.PICKED_UP };

    private final OrderRepository orderRepository;
    private final ProductRepository productRepository;

    public OrderService(OrderRepository orderRepository, ProductRepository productRepository) {
        this.orderRepository = orderRepository;
        this.productRepository = productRepository;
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
        steps.add(new OrderStep(1, OrderStatus.PENDING.label(order.isPickup()), true, false));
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

    /** Orders waiting for the seller to accept or reject (the menu badge). */
    @Transactional(readOnly = true)
    public long countPending(Long sellerId) {
        return orderRepository.countBySellerAndStatus(sellerId, OrderStatus.PENDING.name());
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
                case "new":
                    keep = s == OrderStatus.PENDING;
                    break;
                case "progress":
                    keep = s == OrderStatus.ACCEPTED || s == OrderStatus.PREPARING
                            || s == OrderStatus.READY || s == OrderStatus.OUT_FOR_DELIVERY;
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

    /** The buttons the seller sees for this order (empty when the status is final). */
    public List<OrderAction> getSellerActions(Order order) {
        List<OrderAction> actions = new ArrayList<>();
        boolean pickup = order.isPickup();
        switch (order.getStatus()) {
            case PENDING:
                actions.add(new OrderAction(OrderStatus.ACCEPTED, "قبول الطلب", false));
                actions.add(new OrderAction(OrderStatus.REJECTED, "رفض الطلب", true));
                break;
            case ACCEPTED:
                actions.add(new OrderAction(OrderStatus.PREPARING, "بدء التحضير", false));
                actions.add(new OrderAction(OrderStatus.CANCELLED, "إلغاء الطلب", true));
                break;
            case PREPARING:
                actions.add(new OrderAction(OrderStatus.READY, pickup ? "جاهز للاستلام" : "جاهز للتوصيل", false));
                actions.add(new OrderAction(OrderStatus.CANCELLED, "إلغاء الطلب", true));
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
                break; // DELIVERED, PICKED_UP, REJECTED, CANCELLED: nothing more to do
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
