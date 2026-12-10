package com.axsos.hakora.dto;

import com.axsos.hakora.model.OrderStatus;

/** One button on the seller's order page: move the order to a new status. */
public class OrderAction {

    private final OrderStatus status;
    private final String label;
    private final boolean danger;

    public OrderAction(OrderStatus status, String label, boolean danger) {
        this.status = status;
        this.label = label;
        this.danger = danger;
    }

    public OrderStatus getStatus() { return status; }
    /** The status name, e.g. "ACCEPTED" (sent in the form). */
    public String getName() { return status.name(); }
    public String getLabel() { return label; }
    /** true for reject / cancel (these ask for a confirmation first). */
    public boolean isDanger() { return danger; }
}