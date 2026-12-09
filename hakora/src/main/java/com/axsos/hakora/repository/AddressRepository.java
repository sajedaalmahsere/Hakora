package com.axsos.hakora.repository;

import java.util.List;

import org.springframework.data.repository.CrudRepository;

import com.axsos.hakora.model.Address;

public interface AddressRepository extends CrudRepository<Address, Long> {

    List<Address> findByUserIdOrderByIdAsc(Long userId);
}
