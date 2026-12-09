package kz.edu.shop;

import java.util.LinkedHashMap;
import java.util.Map;

public class Cart {
    private final Map<Product, Integer> items = new LinkedHashMap<>();

    public void add(Product p, int qty) {
        if (qty <= 0) throw new IllegalArgumentException("qty");
        items.merge(p, qty, Integer::sum);
    }

    public void remove(Product p) {
        items.remove(p);
    }

    public int itemCount() {
        return items.values().stream().mapToInt(Integer::intValue).sum();
    }

    public double total() {
        return items.entrySet().stream()
                .mapToDouble(e -> e.getKey().price() * e.getValue()).sum();
    }

    public boolean isEmpty() {
        return items.isEmpty();
    }
}
