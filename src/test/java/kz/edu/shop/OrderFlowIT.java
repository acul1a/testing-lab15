package kz.edu.shop;

import static org.junit.jupiter.api.Assertions.*;
import org.junit.jupiter.api.Tag;
import org.junit.jupiter.api.Test;

/** Интеграциялық тест: Cart + DiscountService + OrderService бірге. Failsafe іске қосады (*IT). */
class OrderFlowIT {
    @Test @Tag("regression")
    void fullOrderFlow() {
        Cart c = new Cart();
        c.add(new Product("Laptop", 200000), 1);
        c.add(new Product("Mouse", 5000), 2);
        OrderService s = new OrderService(new DiscountService());
        assertEquals(210000 * 0.8 * 1.12, s.checkout(c, "VIP20"), 0.01);
    }
}
