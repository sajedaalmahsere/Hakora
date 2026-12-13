package com.axsos.hakora.service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.axsos.hakora.dto.CartItem;
import com.axsos.hakora.dto.CartLine;
import com.axsos.hakora.dto.CartSellerGroup;
import com.axsos.hakora.model.Product;
import com.axsos.hakora.model.SellerProfile;
import com.axsos.hakora.model.User;
import com.axsos.hakora.repository.ProductRepository;

import jakarta.servlet.http.HttpSession;

/**
 * The shopping cart. It lives in the HttpSession – there is no cart table in the database.
 *
 * The session holds a List<CartItem> (product id + quantity only). Everything else (name, price,
 * stock, seller) is read fresh from the database every time, so prices can never come from the browser.
 *
 * Every method that changes the cart also updates the session value "cartCount",
 * which the navbar (partials/site-header.jsp) shows on the cart badge.
 */
@Service
public class CartService {

    /** Session key of the cart list. */
    public static final String CART_KEY = "cart";
    /** Session key of the number on the navbar cart badge (read by site-header.jsp). */
    public static final String COUNT_KEY = "cartCount";
    /** Most a buyer can order of a product whose stock is not tracked (quantity is empty). Same as product-details.jsp. */
    public static final int MAX_UNTRACKED = 99;

    private final ProductRepository productRepository;

    public CartService(ProductRepository productRepository) {
        this.productRepository = productRepository;
    }

    /* ======================= Reading the cart ======================= */

    /**
     * The cart of this session. Creates an empty one the first time.
     * The list is stored in the session, so changing it changes the cart.
     */
    @SuppressWarnings("unchecked") // the session returns Object; we only ever store a List<CartItem> under this key
    public List<CartItem> getCart(HttpSession session) {
        Object cart = session.getAttribute(CART_KEY);
        if (cart == null) {
            List<CartItem> newCart = new ArrayList<>();
            session.setAttribute(CART_KEY, newCart);
            return newCart;
        }
        return (List<CartItem>) cart;
    }

    /** Number shown on the navbar badge: how many different products are in the cart. */
    public int itemCount(HttpSession session) {
        return getCart(session).size();
    }

    /* ======================= Changing the cart ======================= */

    /** Message when a seller tries to buy a product of their own store (i18n-auto.js has the English). */
    public static final String OWN_PRODUCT_ERROR = "ما بتقدر تشتري منتجك.";

    /**
     * true when this product belongs to this user's own store
     * (the product's seller profile belongs to the same user account).
     * A buyer has no store, so for a buyer this is always false.
     */
    public boolean isOwnProduct(Product product, User shopper) {
        if (product == null || shopper == null) {
            return false;
        }
        SellerProfile seller = product.getSeller();
        if (seller == null || seller.getUser() == null) {
            return false;
        }
        return seller.getUser().getId().equals(shopper.getId());
    }

    /**
     * Adds a product. If it is already in the cart, the quantities are added together.
     * shopper = the signed-in user (buyer or seller); a seller can't add their own product.
     *
     * @return null when it worked, otherwise an Arabic error message (the cart is then unchanged)
     */
    public String addItem(HttpSession session, Long productId, int quantity, User shopper) {
        if (quantity < 1) {
            return "الكمية يجب أن تكون 1 على الأقل.";
        }
        Product product = findProduct(productId);
        if (product == null || !isListed(product)) {
            return "هذا المنتج غير متوفر.";
        }
        if (isOwnProduct(product, shopper)) {
            return OWN_PRODUCT_ERROR;
        }
        if (isOutOfStock(product)) {
            return "نفدت كمية «" + product.getName() + "» حالياً.";
        }

        int max = maxQuantity(product);
        CartItem existing = findItem(session, productId);
        int alreadyInCart = existing == null ? 0 : existing.getQuantity();
        if (alreadyInCart + quantity > max) {
            if (alreadyInCart > 0) {
                return "لديك " + alreadyInCart + " من «" + product.getName() + "» في السلة، والكمية المتوفرة "
                        + max + " فقط.";
            }
            return "لا يمكن إضافة أكثر من " + max + " من «" + product.getName() + "»، وهي الكمية المتوفرة.";
        }

        if (existing == null) {
            getCart(session).add(new CartItem(productId, quantity));
        } else {
            existing.setQuantity(alreadyInCart + quantity);
        }
        refreshCount(session);
        return null;
    }

    /**
     * Sets a new quantity for a product that is already in the cart.
     *
     * @return null when it worked, otherwise an Arabic error message (the cart is then unchanged)
     */
    public String updateQuantity(HttpSession session, Long productId, int quantity) {
        CartItem item = findItem(session, productId);
        if (item == null) {
            return "هذا المنتج غير موجود في سلتك.";
        }
        if (quantity < 1) {
            return "الكمية يجب أن تكون 1 على الأقل. لحذف المنتج استخدم زر «حذف».";
        }
        Product product = findProduct(productId);
        if (product == null || !isListed(product) || isOutOfStock(product)) {
            return "هذا المنتج غير متوفر حالياً، يمكنك حذفه من السلة.";
        }
        int max = maxQuantity(product);
        if (quantity > max) {
            return "الكمية المتوفرة من «" + product.getName() + "» هي " + max + " فقط.";
        }
        item.setQuantity(quantity);
        return null;
    }

    /** Removes a product from the cart (does nothing if it isn't there). */
    public void removeItem(HttpSession session, Long productId) {
        List<CartItem> cart = getCart(session);
        for (int i = 0; i < cart.size(); i++) {
            if (cart.get(i).getProductId().equals(productId)) {
                cart.remove(i);
                break;
            }
        }
        refreshCount(session);
    }

    /** Empties the cart (after the orders were placed). */
    public void clearCart(HttpSession session) {
        getCart(session).clear();
        refreshCount(session);
    }

    /* ======================= Cart page data ======================= */

    /**
     * Builds the cart page: one group per seller, in the order the products were added.
     * Each line gets the fresh product, its subtotal and – if something is wrong – a problem message.
     * Products that were deleted from the database are removed from the cart here.
     */
    @Transactional(readOnly = true)
    public List<CartSellerGroup> groupBySeller(HttpSession session) {
        List<CartSellerGroup> groups = new ArrayList<>();
        List<CartItem> cart = getCart(session);
        List<CartItem> deleted = new ArrayList<>();

        for (CartItem item : cart) {
            Product product = findProduct(item.getProductId());
            if (product == null) {
                deleted.add(item); // the seller deleted the product
                continue;
            }

            BigDecimal price = product.getPrice() == null ? BigDecimal.ZERO : product.getPrice();
            BigDecimal subtotal = price.multiply(BigDecimal.valueOf(item.getQuantity()));
            int max = maxQuantity(product);
            String problem = null;
            if (!isListed(product)) {
                problem = "لم يعد هذا المنتج معروضاً للبيع.";
            } else if (isOutOfStock(product)) {
                problem = "نفدت الكمية حالياً.";
            } else if (item.getQuantity() > max) {
                problem = "الكمية المتوفرة الآن " + max + " فقط، عدّل الكمية.";
            }

            CartLine line = new CartLine(product, item.getQuantity(), subtotal, max, problem);
            findOrCreateGroup(groups, product).addLine(line);
        }

        if (!deleted.isEmpty()) {
            cart.removeAll(deleted);
            refreshCount(session);
        }
        return groups;
    }

    /** Total of all sellers' subtotals (lines with a problem are not counted). */
    public BigDecimal cartTotal(List<CartSellerGroup> groups) {
        BigDecimal total = BigDecimal.ZERO;
        for (CartSellerGroup group : groups) {
            total = total.add(group.getSubtotal());
        }
        return total;
    }

    /** All quantities added together – the «N قطعة» in the cart subtitle (e.g. 2 + 3 = 5 pieces). */
    public int pieceCount(List<CartSellerGroup> groups) {
        int pieces = 0;
        for (CartSellerGroup group : groups) {
            for (CartLine line : group.getLines()) {
                pieces = pieces + line.getQuantity();
            }
        }
        return pieces;
    }

    /** true when at least one line has a problem – the buyer must fix it before checkout. */
    public boolean hasProblems(List<CartSellerGroup> groups) {
        for (CartSellerGroup group : groups) {
            for (CartLine line : group.getLines()) {
                if (!line.isOk()) {
                    return true;
                }
            }
        }
        return false;
    }

    /* ======================= Helpers ======================= */

    /** Keeps the navbar badge number in the session up to date. */
    private void refreshCount(HttpSession session) {
        session.setAttribute(COUNT_KEY, itemCount(session));
    }

    private Product findProduct(Long productId) {
        if (productId == null) {
            return null;
        }
        Optional<Product> found = productRepository.findById(productId);
        if (found.isPresent()) {
            return found.get();
        }
        return null;
    }

    private CartItem findItem(HttpSession session, Long productId) {
        for (CartItem item : getCart(session)) {
            if (item.getProductId().equals(productId)) {
                return item;
            }
        }
        return null;
    }

    /** The group of this product's seller; created and added to the list the first time. */
    private CartSellerGroup findOrCreateGroup(List<CartSellerGroup> groups, Product product) {
        for (CartSellerGroup group : groups) {
            if (group.getSeller().getId().equals(product.getSeller().getId())) {
                return group;
            }
        }
        CartSellerGroup group = new CartSellerGroup(product.getSeller());
        groups.add(group);
        return group;
    }

     /** Same rule as the store pages (CatalogService.getListedProduct): shown by the seller, with a name and a price. */
    private boolean isListed(Product p) {
        return p.isAvailability()
                && !p.isExpired()
                && p.getName() != null && !p.getName().trim().isEmpty()
                && p.getPrice() != null && p.getPrice().signum() > 0;
    }

    /** Quantity 0 (or less) = sold out. An empty quantity means the seller doesn't track stock. */
    private boolean isOutOfStock(Product p) {
        return p.getQuantity() != null && p.getQuantity() <= 0;
    }

    /** The most a buyer may have in the cart: the stock, or MAX_UNTRACKED when stock isn't tracked. */
    private int maxQuantity(Product p) {
        if (p.getQuantity() == null) {
            return MAX_UNTRACKED;
        }
        return p.getQuantity();
    }
}
