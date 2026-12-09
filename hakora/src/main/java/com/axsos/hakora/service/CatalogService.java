package com.axsos.hakora.service;

import java.util.List;

import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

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

    /** All categories, sorted by name (empty list when there are none). */
    public List<Category> getCategories() {
        return categoryRepository.findAllByOrderByNameAsc();
    }

    /** The newest products that are available, in stock and have a name and a price. */
    public List<Product> getFeaturedProducts(int limit) {
        return productRepository.findDisplayable(PageRequest.of(0, limit));
    }

    /** Products page: all products marked as available (newest first). */
    public List<Product> getListedProducts() {
        return productRepository.findListed();
    }
}
