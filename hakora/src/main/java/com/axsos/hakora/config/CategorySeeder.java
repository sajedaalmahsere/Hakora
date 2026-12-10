package com.axsos.hakora.config;

import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import com.axsos.hakora.model.Category;
import com.axsos.hakora.repository.CategoryRepository;

/**
 * Creates the store's product categories when the app starts, so a new (empty) database works right away.
 *
 * - Only categories that are MISSING are added. Running the app again never creates duplicates
 *   and never changes or deletes categories that already exist.
 * - The names must match home.jsp exactly: its category tiles find their filter link by name.
 *   If you rename a category here, rename it in home.jsp too.
 */
@Component
public class CategorySeeder implements CommandLineRunner {

    /** { name, description } */
    private static final String[][] CATEGORIES = {
            { "الخضار", "خضار طازجة من المزارع المحلية." },
            { "الفواكه", "فواكه موسمية طازجة من المزارعين." },
            { "زيت الزيتون", "زيت زيتون بلدي من المعاصر المحلية." },
            { "المخللات والمونة", "مخللات ومونة بيتية: مكدوس، زعتر، مربيات وغيرها." },
            { "الأكلات البيتية", "أكلات محضّرة في البيت بأيدي منتجين محليين." },
            { "المنتجات الموسمية", "منتجات تتوفر في مواسمها فقط." },
    };

    private final CategoryRepository categoryRepository;

    public CategorySeeder(CategoryRepository categoryRepository) {
        this.categoryRepository = categoryRepository;
    }

    @Override
    public void run(String... args) {
        for (String[] category : CATEGORIES) {
            String name = category[0];
            String description = category[1];
            if (!categoryRepository.existsByName(name)) {
                categoryRepository.save(new Category(name, description));
                System.out.println("Added category: " + name);
            }
        }
    }
}
