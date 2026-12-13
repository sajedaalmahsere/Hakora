package com.axsos.hakora.service;

import java.util.List;
import java.time.LocalDateTime;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.ArrayList;
import java.util.Optional;
import com.axsos.hakora.model.Category;
import com.axsos.hakora.model.Product;
import com.axsos.hakora.repository.CategoryRepository;
import com.axsos.hakora.repository.ProductRepository;

/** Read-only catalogue data for the store pages. */
@Service
@Transactional(readOnly = true)
public class CatalogService {

    private final CategoryRepository categoryRepository;
    private final ProductRepository productRepository;

    public CatalogService(CategoryRepository categoryRepository, ProductRepository productRepository) {
        this.categoryRepository = categoryRepository;
        this.productRepository = productRepository;
    }

     /** Products published before this moment have passed their 24 hours. */
    private LocalDateTime cutoff() {
        return LocalDateTime.now().minusHours(Product.LIFETIME_HOURS);
    }

    /** All categories, sorted by name (empty list when there are none). */
    public List<Category> getCategories() {
        return categoryRepository.findAllByOrderByNameAsc();
    }

    /** The newest products that are available, in stock and have a name and a price. */
    public List<Product> getFeaturedProducts(int limit) {
                return productRepository.findDisplayable(PageRequest.of(0, limit), cutoff());
    }

    /** Products page: all products marked as available (newest first). */
    public List<Product> getListedProducts() {
         return productRepository.findListed(cutoff());
    }

        /**
     * One product for the details page. Same rule as the products page: it must be marked as
     * available and have a name and a positive price. Returns null otherwise.
     */
    public Product getListedProduct(Long id) {
        Optional<Product> found = productRepository.findById(id);
        if (!found.isPresent()) {
            return null;
        }
        Product p = found.get();
         boolean listed = p.isAvailability()
                && !p.isExpired()
                && p.getName() != null && !p.getName().trim().isEmpty()
                && p.getPrice() != null && p.getPrice().signum() > 0;
        return listed ? p : null;
    }

    /** Up to {@code limit} other listed products: the ones in the same category first, then the rest. */
    public List<Product> getRelatedProducts(Product product, int limit) {
        List<Product> sameCategory = new ArrayList<>();
        List<Product> others = new ArrayList<>();
        for (Product p : productRepository.findListed(cutoff())) {
            if (p.getId().equals(product.getId())) {
                continue; // not the product itself
            }
            if (p.getCategory().getId().equals(product.getCategory().getId())) {
                sameCategory.add(p);
            } else {
                others.add(p);
            }
        }
        sameCategory.addAll(others);
        return sameCategory.size() > limit ? sameCategory.subList(0, limit) : sameCategory;
    }
}
