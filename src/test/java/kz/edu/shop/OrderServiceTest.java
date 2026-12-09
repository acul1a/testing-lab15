package kz.edu.shop;

import static org.junit.jupiter.api.Assertions.*;
import org.junit.jupiter.api.Tag;
import org.junit.jupiter.api.Test;

class OrderServiceTest {
    private final OrderService s = new OrderService(new DiscountService());

    private Cart cartWith1000() {
        Cart c = new Cart(); c.add(new Product("Item", 1000), 1); return c;
    }

    @Test @Tag("smoke")
    void checkoutAddsTax() { assertEquals(1120, s.checkout(cartWith1000(), null), 0.001); }

    @Test @Tag("smoke")
    void checkoutAppliesDiscountThenTax() {
        assertEquals(1008, s.checkout(cartWith1000(), "SAVE10"), 0.001);
    }

    @Test @Tag("smoke")
    void emptyCartRejected() {
        assertThrows(IllegalStateException.class, () -> s.checkout(new Cart(), null));
    }

    @Test @Tag("regression")
    void vipDiscountWithTax() {
        assertEquals(896, s.checkout(cartWith1000(), "VIP20"), 0.001);
    }
}
