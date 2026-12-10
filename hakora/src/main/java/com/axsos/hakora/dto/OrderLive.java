package com.axsos.hakora.dto;

import java.util.List;

/** The live status of one order. It is sent as JSON to order-live.js (GET /buyer/orders/live). */
public class OrderLive {

    private final Long id;
    private final String status;        // e.g. "PREPARING"
    private final String label;         // e.g. "قيد التحضير"
    private final String group;         // active | done | cancelled
    private final boolean cancellable;  // true only while PENDING
    private final List<OrderStep> steps;

    public OrderLive(Long id, String status, String label, String group, boolean cancellable, List<OrderStep> steps) {
        this.id = id;
        this.status = status;
        this.label = label;
        this.group = group;
        this.cancellable = cancellable;
        this.steps = steps;
    }

    public Long getId() { return id; }
    public String getStatus() { return status; }
    public String getLabel() { return label; }
    public String getGroup() { return group; }
    public boolean isCancellable() { return cancellable; }
    public List<OrderStep> getSteps() { return steps; }
}