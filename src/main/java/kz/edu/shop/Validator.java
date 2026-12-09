package kz.edu.shop;

public class Validator {
    public boolean isValidEmail(String s) {
        return s != null && s.matches("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+$");
    }

    public boolean isValidPhone(String s) {
        return s != null && s.matches("^\\+7\\d{10}$");
    }
}
