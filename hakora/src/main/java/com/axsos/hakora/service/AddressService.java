package com.axsos.hakora.service;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.axsos.hakora.dto.AddressForm;
import com.axsos.hakora.model.Address;
import com.axsos.hakora.model.Order;
import com.axsos.hakora.model.User;
import com.axsos.hakora.repository.AddressRepository;
import com.axsos.hakora.repository.OrderRepository;

@Service
public class AddressService {

    /** Cities offered in the address form. */
    public static final List<String> CITIES = Arrays.asList(
            "رام الله", "البيرة", "نابلس", "الخليل", "بيت لحم", "جنين",
            "طولكرم", "قلقيلية", "أريحا", "سلفيت", "طوباس", "القدس");

    private final AddressRepository addressRepository;
    private final OrderRepository orderRepository;

    public AddressService(AddressRepository addressRepository, OrderRepository orderRepository) {
        this.addressRepository = addressRepository;
        this.orderRepository = orderRepository;
    }

    public boolean isKnownCity(String city) {
        return CITIES.contains(city);
    }

    @Transactional(readOnly = true)
    public List<Address> getAddresses(Long userId) {
        return addressRepository.findByUserIdOrderByIdAsc(userId);
    }

    /** The address if it exists AND belongs to this user, otherwise null. */
    @Transactional(readOnly = true)
    public Address getAddress(Long addressId, Long userId) {
        Optional<Address> found = addressRepository.findById(addressId);
        if (found.isPresent() && found.get().getUser().getId().equals(userId)) {
            return found.get();
        }
        return null;
    }

    /** Fills a form with an address's values (for the edit page). */
    public AddressForm toForm(Address address) {
        AddressForm form = new AddressForm();
        form.setCity(address.getCity());
        form.setStreet(address.getStreet());
        form.setDetails(address.getDetails());
        return form;
    }

    @Transactional
    public Address create(AddressForm form, User user) {
        Address address = new Address();
        address.setCity(form.getCity());
        address.setStreet(form.getStreet());
        address.setDetails(form.getDetails());
        address.setUser(user);
        return addressRepository.save(address);
    }

    /**
     * Editing is safe for old orders: an order copied the address when it was placed,
     * so changing the saved address only affects future orders.
     *
     * @return the saved address, or null if it isn't this user's
     */
    @Transactional
    public Address update(Long addressId, AddressForm form, Long userId) {
        Address address = getAddress(addressId, userId);
        if (address == null) {
            return null;
        }
        address.setCity(form.getCity());
        address.setStreet(form.getStreet());
        address.setDetails(form.getDetails());
        return addressRepository.save(address);
    }

    /**
     * Deletes the address.
     *
     * Problem: orders.address_id points to the address the order used, and the database refuses
     * to delete a row that another row still points to (foreign key), so a plain delete fails.
     *
     * Chosen solution (no ERD change): first unlink those orders (address_id = null), then delete.
     * Nothing is lost, because every order keeps its own copy of the delivery details
     * (recipient, city, street, details, instructions) – the order page shows that copy.
     * Both steps are in one @Transactional method: if the delete fails, the unlinking is undone too.
     *
     * @return true if deleted, false if it isn't this user's
     */
    @Transactional
    public boolean delete(Long addressId, Long userId) {
        Address address = getAddress(addressId, userId);
        if (address == null) {
            return false;
        }
        List<Order> orders = orderRepository.findByAddressId(addressId);
        for (Order order : orders) {
            order.setAddress(null);
            orderRepository.save(order);
        }
        addressRepository.delete(address);
        return true;
    }
}
