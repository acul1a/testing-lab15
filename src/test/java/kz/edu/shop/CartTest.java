package kz.edu.shop;

import static org.junit.jupiter.api.Assertions.*;
import org.junit.jupiter.api.Tag;
import org.junit.jupiter.api.Test;

class CartTest {
    private final Product pen = new Product("Pen", 100);
    private final Product book = new Product("Book", 500);

    @Test @Tag("smoke")
    void newCartIsEmpty() { assertTrue(new Cart().isEmpty()); }

    @Test @Tag("smoke")
    void addIncreasesCount() {
        Cart c = new Cart(); c.add(pen, 3);
        assertEquals(3, c.itemCount());
    }

    @Test @Tag("smoke")
    void totalIsSumOfPrices() {
        Cart c = new Cart(); c.add(pen, 2); c.add(book, 1);
        assertEquals(700, c.total(), 0.001);
    }

    @Test @Tag("smoke")
    void sameProductQuantitiesMerge() {
        Cart c = new Cart(); c.add(pen, 1); c.add(pen, 4);
        assertEquals(5, c.itemCount());
    }

    @Test @Tag("regression")
    void removeDeletesProduct() {
        Cart c = new Cart(); c.add(pen, 2); c.remove(pen);
        assertTrue(c.isEmpty());
    }

    @Test @Tag("regression")
    void zeroQuantityRejected() {
        assertThrows(IllegalArgumentException.class, () -> new Cart().add(pen, 0));
    }

    @Test @Tag("regression")
    void negativePriceRejected() {
        assertThrows(IllegalArgumentException.class, () -> new Product("X", -1));
    }
}
