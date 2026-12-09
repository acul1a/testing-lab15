package kz.edu.shop;

import static org.junit.jupiter.api.Assertions.*;
import org.junit.jupiter.api.Tag;
import org.junit.jupiter.api.Test;

class DiscountServiceTest {
    private final DiscountService d = new DiscountService();

    @Test @Tag("smoke")
    void save10GivesTenPercent() { assertEquals(900, d.apply(1000, "SAVE10"), 0.001); }

    @Test @Tag("smoke")
    void vip20GivesTwentyPercent() { assertEquals(800, d.apply(1000, "VIP20"), 0.001); }

    @Test @Tag("smoke")
    void unknownCodeNoDiscount() { assertEquals(1000, d.apply(1000, "ABC"), 0.001); }

    @Test @Tag("regression")
    void nullCodeNoDiscount() { assertEquals(1000, d.apply(1000, null), 0.001); }

    @Test @Tag("regression")
    void negativeTotalRejected() {
        assertThrows(IllegalArgumentException.class, () -> d.apply(-1, "SAVE10"));
    }

    @Test @Tag("regression")
    void zeroTotalStaysZero() { assertEquals(0, d.apply(0, "VIP20"), 0.001); }
}
