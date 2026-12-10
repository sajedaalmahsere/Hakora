package com.axsos.hakora.dto;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import com.axsos.hakora.model.SellerProfile;

/**
 * All cart lines of ONE seller, plus that seller's subtotal.
 * The cart page shows one box per seller, and checkout will create one order per seller.
 */
public class CartSellerGroup {

    private SellerProfile seller;
    private List<CartLine> lines = new ArrayList<>();
    /** Sum of the subtotals of this seller's lines that can be bought (lines with a problem are not counted). */
    private BigDecimal subtotal = BigDecimal.ZERO;

    public CartSellerGroup(SellerProfile seller) {
        this.seller = seller;
    }

    /** Adds a line and, if it can be bought, its subtotal to the seller subtotal. */
    public void addLine(CartLine line) {
        lines.add(line);
        if (line.isOk()) {
            subtotal = subtotal.add(line.getSubtotal());
        }
    }

    /** All quantities of this seller's lines added together – the «N قطع» on the checkout pages. */
    public int getPieceCount() {
        int pieces = 0;
        for (CartLine line : lines) {
            pieces = pieces + line.getQuantity();
        }
        return pieces;
    }

    public SellerProfile getSeller() { return seller; }
    public List<CartLine> getLines() { return lines; }
    public BigDecimal getSubtotal() { return subtotal; }
}
