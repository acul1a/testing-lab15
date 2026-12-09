package kz.edu.shop;

import static org.junit.jupiter.api.Assertions.*;
import org.junit.jupiter.api.Tag;
import org.junit.jupiter.api.Test;

class ValidatorTest {
    private final Validator v = new Validator();

    @Test @Tag("regression")
    void validEmail() { assertTrue(v.isValidEmail("a.b@mail.kz")); }

    @Test @Tag("regression")
    void invalidEmail() { assertFalse(v.isValidEmail("abc@")); }

    @Test @Tag("regression")
    void nullEmail() { assertFalse(v.isValidEmail(null)); }

    @Test @Tag("regression")
    void validPhone() { assertTrue(v.isValidPhone("+77011234567")); }

    @Test @Tag("regression")
    void invalidPhone() { assertFalse(v.isValidPhone("87011234567")); }
}
