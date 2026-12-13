package com.axsos.hakora.service;

import java.time.LocalDateTime;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.axsos.hakora.model.Product;
import com.axsos.hakora.repository.OrderRepository;
import com.axsos.hakora.repository.ProductRepository;

/**
 * Removes the products whose 24 hours are over. It runs by itself: 1 minute after the app starts,
 * then every 10 minutes.
 *
 *   - a product nobody ever ordered is deleted (the row AND its image file)
 *   - a product that is part of an order can't be deleted (the order needs it), so it is archived:
 *     the store and the seller's list don't show it any more
 */
@Service
public class ProductCleanupService {

    private static final Logger log = LoggerFactory.getLogger(ProductCleanupService.class);

    private final ProductRepository productRepository;
    private final OrderRepository orderRepository;
    private final ImageStorageService imageStorage;

    public ProductCleanupService(ProductRepository productRepository, OrderRepository orderRepository,
                                 ImageStorageService imageStorage) {
        this.productRepository = productRepository;
        this.orderRepository = orderRepository;
        this.imageStorage = imageStorage;
    }

    @Scheduled(initialDelay = 60_000, fixedDelay = 600_000)
    @Transactional
    public void deleteExpiredProducts() {
        LocalDateTime cutoff = LocalDateTime.now().minusHours(Product.LIFETIME_HOURS);
        int deleted = 0;
        int archived = 0;

        for (Product product : productRepository.findByPublishedAtBeforeAndArchivedFalse(cutoff)) {
            if (orderRepository.existsByOrderItems_Product_Id(product.getId())) {
                product.setArchived(true);
                productRepository.save(product);
                archived++;
            } else {
                String imageUrl = product.getImageUrl();
                productRepository.delete(product);
                productRepository.flush();          // if the database refuses, we stop before touching the image
                if (imageUrl != null) {
                    imageStorage.delete(imageUrl);  // the product is gone, so its image file can go too
                }
                deleted++;
            }
        }
        if (deleted > 0 || archived > 0) {
            log.info("Expired products: {} deleted, {} archived (part of orders)", deleted, archived);
        }
    }
}