package kz.edu.shop;

public record Product(String name, double price) {
    public Product {
        if (name == null || name.isBlank()) throw new IllegalArgumentException("name");
        if (price < 0) throw new IllegalArgumentException("price");
    }
}
