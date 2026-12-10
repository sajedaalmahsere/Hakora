package com.axsos.hakora.dto;

import java.io.Serializable;

/**
 * One line of the shopping cart, as it is kept in the HttpSession.
 *
 * It stores ONLY the product id and the quantity. The product's name, price, stock and seller
 * are always read fresh from the database (see CartService.groupBySeller), so a price change
 * by the seller is shown immediately and nobody can change a price in the browser.
 *
 * "implements Serializable": Tomcat may save sessions to disk (for example when the app restarts
 * in development) – objects stored in a session must be serializable for that to work.
 */
public class CartItem implements Serializable {

    private static final long serialVersionUID = 1L;

    private Long productId;
    private int quantity;

    public CartItem() {
    }

    public CartItem(Long productId, int quantity) {
        this.productId = productId;
        this.quantity = quantity;
    }

    public Long getProductId() { return productId; }
    public void setProductId(Long productId) { this.productId = productId; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
}
