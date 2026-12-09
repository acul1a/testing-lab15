package kz.edu.shop;

public class OrderService {
    public static final double TAX_RATE = 0.12;
    private final DiscountService discounts;

    public OrderService(DiscountService discounts) {
        this.discounts = discounts;
    }

    public double checkout(Cart cart, String code) {
        if (cart.isEmpty()) throw new IllegalStateException("empty cart");
        double discounted = discounts.apply(cart.total(), code);
        return discounted * (1 + TAX_RATE);
    }
}
