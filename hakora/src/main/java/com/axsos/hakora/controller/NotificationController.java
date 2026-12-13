
package com.axsos.hakora.controller;

import java.security.Principal;
import java.util.List;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.axsos.hakora.model.Notification;
import com.axsos.hakora.model.User;
import com.axsos.hakora.repository.NotificationRepository;
import com.axsos.hakora.service.UserService;

@RestController
@RequestMapping("/api/notifications")
public class NotificationController {

    private final NotificationRepository notificationRepository;
    private final UserService userService;

    public NotificationController(
            NotificationRepository notificationRepository,
            UserService userService) {
        this.notificationRepository = notificationRepository;
        this.userService = userService;
    }

    // Get all notifications belonging to the logged-in user.

@GetMapping
public ResponseEntity<List<NotificationData>> getNotifications(Principal principal) {

    User user = userService.findByEmail(principal.getName());

    if (user == null) {
        return ResponseEntity.notFound().build();
    }

    List<NotificationData> notifications =
            notificationRepository.findByUser_IdOrderByCreatedAtDesc(user.getId())
                    .stream()
                    .map(n -> new NotificationData(
                            n.getId(),
                            n.getTitle(),
                            n.getMessage(),
                            n.getType(),
                            n.getCreatedAt(),
                            n.isRead(),
                            n.getOrder() != null ? n.getOrder().getId() : null,
                            n.getProduct() != null ? n.getProduct().getId() : null
                    ))
                    .toList();

    return ResponseEntity.ok(notifications);
}


    // Get the unread notification count.
    @GetMapping("/unread-count")
    public ResponseEntity<Long> getUnreadCount(Principal principal) {

        User user = userService.findByEmail(principal.getName());

        if (user == null) {
            return ResponseEntity.notFound().build();
        }

        long count = notificationRepository
                .countByUser_IdAndIsReadFalse(user.getId());

        return ResponseEntity.ok(count);
    }

    // Mark one of the logged-in user's notifications as read.
    @PostMapping("/{id}/read")
    public ResponseEntity<Void> markAsRead(
            @PathVariable Long id,
            Principal principal) {

        User user = userService.findByEmail(principal.getName());

        if (user == null) {
            return ResponseEntity.notFound().build();
        }

        return notificationRepository
                .findByIdAndUser_Id(id, user.getId())
                .map(notification -> {
                    notification.setRead(true);
                    notificationRepository.save(notification);
                    return ResponseEntity.noContent().<Void>build();
                })
                .orElse(ResponseEntity.notFound().build());
    }

    // A small response object avoids exposing JPA entities directly.
    public record NotificationData(
        Long id,
        String title,
        String message,
        String type,
        java.time.LocalDateTime createdAt,
        boolean read,
        Long orderId,
        Long productId
){}
}
