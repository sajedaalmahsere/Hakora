package com.axsos.hakora.dto;

/**
 * One saved address of a buyer, for the admin user page.
 */
public class AdminAddressRow {

    private String city;
    private String street;
    private String details;
    private boolean primary;   // the address marked as default («العنوان الأساسي»)

    /** Creates the row. */
    public AdminAddressRow(String city, String street, String details, boolean primary) {
        this.city = city;
        this.street = street;
        this.details = details;
        this.primary = primary;
    }

    /** The city. */
    public String getCity() {
        return city;
    }

    /** The street. */
    public String getStreet() {
        return street;
    }

    /** Extra details (building, floor ...). */
    public String getDetails() {
        return details;
    }

    /** True for the default address. */
    public boolean isPrimary() {
        return primary;
    }
}
