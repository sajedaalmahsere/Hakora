package com.axsos.hakora.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.axsos.hakora.model.Category;

public interface CategoryRepository extends JpaRepository<Category, Long> {

    List<Category> findAllByOrderByNameAsc();

    boolean existsByName(String name);
}
