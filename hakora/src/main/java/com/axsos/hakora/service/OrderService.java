package com.axsos.hakora.service;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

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

    /** Keeps only the orders of one group: "active", "done" or "cancelled" ("all" keeps everything). */
    public List<Order> filterByGroup(List<Order> orders, String group) {
        if (group == null || group.equals("all")) {
            return orders;
        }
        List<Order> result = new ArrayList<>();
        for (Order order : orders) {
            if (order.getStatusGroup().equals(group)) {
                result.add(order);
            }
        }
        return result;
    }

    public int countByGroup(List<Order> orders, String group) {
        return filterByGroup(orders, group).size();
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
     * Buyer cancels an order. Allowed only while PENDING.
     * The quantities go back to the products' stock (checkout took them out).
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
            return "لا يمكن إلغاء هذا الطلب، فقد بدأ البائع بمعالجته.";
        }
        order.setOrderStatus(OrderStatus.CANCELLED.name());
        for (OrderItem item : order.getOrderItems()) {
            Product product = item.getProduct();
            if (product.getQuantity() != null && item.getQuantity() != null) {
                product.setQuantity(product.getQuantity() + item.getQuantity());
                productRepository.save(product);
            }
        }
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
}
