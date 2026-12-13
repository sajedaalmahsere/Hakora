package com.axsos.hakora.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.axsos.hakora.model.SellerProfile;

/**
 * Reads the seller_profiles table (the stores). Used by the admin dashboard.
 * No own methods: only the built-in findAll() and findById() are used. The table itself is unchanged.
 */
public interface SellerProfileRepository extends JpaRepository<SellerProfile, Long> {
}
