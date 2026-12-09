package com.axsos.hakora.dto;

/** One step of the order timeline on the order details page. */
public class OrderStep {

    private final int number;
    private final String label;
    private final boolean done;
    private final boolean current;

    public OrderStep(int number, String label, boolean done, boolean current) {
        this.number = number;
        this.label = label;
        this.done = done;
        this.current = current;
    }

    public int getNumber() { return number; }
    public String getLabel() { return label; }
    public boolean isDone() { return done; }
    public boolean isCurrent() { return current; }
}
