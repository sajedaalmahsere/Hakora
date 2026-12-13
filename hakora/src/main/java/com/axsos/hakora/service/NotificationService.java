package com.axsos.hakora.service;

import org.springframework.stereotype.Service;

import com.axsos.hakora.model.Notification;
import com.axsos.hakora.model.Order;
import com.axsos.hakora.model.OrderStatus;
import com.axsos.hakora.model.Product;
import com.axsos.hakora.model.User;
import com.axsos.hakora.repository.NotificationRepository;

@Service
public class NotificationService {

    private final NotificationRepository notificationRepository;

    public NotificationService(NotificationRepository notificationRepository) {
        this.notificationRepository = notificationRepository;
    }

    // Notify the seller when a new order is placed.
    public void notifyNewOrder(Order order) {
        if (order.getSeller() == null || order.getSeller().getUser() == null) {
            return;
        }

        User seller = order.getSeller().getUser();

        Notification notification = new Notification();
        notification.setUser(seller);
        notification.setOrder(order);
        notification.setType(Notification.NEW_ORDER);
        notification.setTitle("طلب جديد");
        notification.setMessage(
            "لديك طلب جديد رقم #" + order.getId()
        );

        notificationRepository.save(notification);
    }

    // Notify the seller when a product's stock reaches zero.
    public void notifyOutOfStock(Product product) {
        if (product.getSeller() == null || product.getSeller().getUser() == null) {
            return;
        }

        Notification notification = new Notification();
        notification.setUser(product.getSeller().getUser());
        notification.setProduct(product);
        notification.setType(Notification.OUT_OF_STOCK);
        notification.setTitle("نفدت الكمية");
        notification.setMessage(
            "نفدت كمية المنتج «" + product.getName() + "»."
        );

        notificationRepository.save(notification);
    }

    // Notify the buyer when their order status changes.
    public void notifyOrderStatusChanged(Order order) {
        if (order.getCustomer() == null) {
            return;
        }

        Notification notification = new Notification();
        notification.setUser(order.getCustomer());
        notification.setOrder(order);
        notification.setType(Notification.ORDER_STATUS_CHANGED);
        notification.setTitle("تحديث حالة الطلب");
        notification.setMessage(
            "تم تحديث حالة طلبك رقم #" + order.getId()
            + " إلى «" + order.getStatusLabel() + "»."
        );

        notificationRepository.save(notification);
    }
}