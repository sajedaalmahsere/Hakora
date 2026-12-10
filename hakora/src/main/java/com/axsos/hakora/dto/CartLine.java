package com.axsos.hakora.dto;

import java.math.BigDecimal;

import com.axsos.hakora.model.Product;

/**
 * One row on the cart page: a CartItem joined with the fresh Product from the database.
 * Built by CartService.groupBySeller(); never stored in the session.
 */
public class CartLine {

    private Product product;
    private int quantity;
    /** product.price × quantity, calculated on the server. */
    private BigDecimal subtotal;
    /** The most the buyer may order right now (the stock). */
    private int maxQuantity;
    /** null when the line is OK, otherwise a short Arabic message (out of stock, hidden, too many). */
    private String problem;

    public CartLine(Product product, int quantity, BigDecimal subtotal, int maxQuantity, String problem) {
        this.product = product;
        this.quantity = quantity;
        this.subtotal = subtotal;
        this.maxQuantity = maxQuantity;
        this.problem = problem;
    }

    public Product getProduct() { return product; }
    public int getQuantity() { return quantity; }
    public BigDecimal getSubtotal() { return subtotal; }
    public int getMaxQuantity() { return maxQuantity; }
    public String getProblem() { return problem; }

    /** true when this line can be bought as it is (used by the JSP and by the totals). */
    public boolean isOk() { return problem == null; }
}
