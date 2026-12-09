package kz.edu.shop;

public class DiscountService {
    public double apply(double total, String code) {
        if (total < 0) throw new IllegalArgumentException("total");
        if (code == null) return total;
        return switch (code) {
            case "SAVE10" -> total * 0.90;
            case "VIP20" -> total * 0.80;
            default -> total;
        };
    }
}
