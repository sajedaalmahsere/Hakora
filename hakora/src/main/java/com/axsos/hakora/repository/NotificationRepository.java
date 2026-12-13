
package com.axsos.hakora.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.repository.CrudRepository;

import com.axsos.hakora.model.Notification;

public interface NotificationRepository extends CrudRepository<Notification, Long> {

    // Get all notifications of a specific user
    List<Notification> findByUser_IdOrderByCreatedAtDesc(Long userId);

    // Get unread notifications
    List<Notification> findByUser_IdAndIsReadFalseOrderByCreatedAtDesc(Long userId);

    // Count unread notifications
    long countByUser_IdAndIsReadFalse(Long userId);

    // Find a notification belonging to a specific user
    Optional<Notification> findByIdAndUser_Id(Long id, Long userId);
}
