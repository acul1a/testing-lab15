#!/bin/bash
# Лаб 15: шағын Maven жобасын құрады (JUnit 5, JaCoCo, Failsafe, PIT)
set -e
P=kz/edu/shop
mkdir -p src/main/java/$P src/test/java/$P

cat > pom.xml <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
  <modelVersion>4.0.0</modelVersion>
  <groupId>kz.edu</groupId>
  <artifactId>shop</artifactId>
  <version>1.0</version>

  <properties>
    <maven.compiler.release>21</maven.compiler.release>
    <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    <junit.version>5.11.4</junit.version>
    <!-- Профильдер осы мәндерді ауыстырады -->
    <test.groups>smoke | regression</test.groups>
    <test.excluded>ui</test.excluded>
    <test.rerun>2</test.rerun>
  </properties>

  <dependencies>
    <dependency>
      <groupId>org.junit.jupiter</groupId>
      <artifactId>junit-jupiter</artifactId>
      <version>${junit.version}</version>
      <scope>test</scope>
    </dependency>
  </dependencies>

  <build>
    <plugins>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-surefire-plugin</artifactId>
        <version>3.5.2</version>
        <configuration>
          <groups>${test.groups}</groups>
          <excludedGroups>${test.excluded}</excludedGroups>
          <rerunFailingTestsCount>${test.rerun}</rerunFailingTestsCount>
          <testFailureIgnore>true</testFailureIgnore>
        </configuration>
      </plugin>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-failsafe-plugin</artifactId>
        <version>3.5.2</version>
        <configuration>
          <groups>${test.groups}</groups>
          <excludedGroups>${test.excluded}</excludedGroups>
          <rerunFailingTestsCount>${test.rerun}</rerunFailingTestsCount>
          <testFailureIgnore>true</testFailureIgnore>
        </configuration>
        <executions>
          <execution>
            <goals>
              <goal>integration-test</goal>
              <goal>verify</goal>
            </goals>
          </execution>
        </executions>
      </plugin>
      <plugin>
        <groupId>org.jacoco</groupId>
        <artifactId>jacoco-maven-plugin</artifactId>
        <version>0.8.13</version>
        <executions>
          <execution>
            <goals><goal>prepare-agent</goal></goals>
          </execution>
          <execution>
            <id>report</id>
            <phase>verify</phase>
            <goals><goal>report</goal></goals>
          </execution>
        </executions>
      </plugin>
      <plugin>
        <groupId>org.pitest</groupId>
        <artifactId>pitest-maven</artifactId>
        <version>1.17.4</version>
        <dependencies>
          <dependency>
            <groupId>org.pitest</groupId>
            <artifactId>pitest-junit5-plugin</artifactId>
            <version>1.2.1</version>
          </dependency>
        </dependencies>
        <configuration>
          <targetClasses><param>kz.edu.shop.*</param></targetClasses>
          <targetTests><param>kz.edu.shop.*Test</param></targetTests>
        </configuration>
      </plugin>
    </plugins>
  </build>

  <profiles>
    <profile>
      <id>smoke</id>
      <properties>
        <test.groups>smoke</test.groups>
        <skipITs>true</skipITs>
      </properties>
    </profile>
    <profile>
      <id>regression</id>
      <properties>
        <test.groups>smoke | regression</test.groups>
      </properties>
    </profile>
    <profile>
      <id>ui</id>
      <properties>
        <test.groups>ui</test.groups>
        <test.excluded>none</test.excluded>
      </properties>
    </profile>
  </profiles>
</project>
EOF

cat > .gitignore <<'EOF'
target/
.idea/
*.iml
EOF

cat > src/main/java/$P/Product.java <<'EOF'
package kz.edu.shop;

public record Product(String name, double price) {
    public Product {
        if (name == null || name.isBlank()) throw new IllegalArgumentException("name");
        if (price < 0) throw new IllegalArgumentException("price");
    }
}
EOF

cat > src/main/java/$P/Cart.java <<'EOF'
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
EOF

cat > src/main/java/$P/DiscountService.java <<'EOF'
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
EOF

cat > src/main/java/$P/OrderService.java <<'EOF'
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
EOF

cat > src/main/java/$P/Validator.java <<'EOF'
package kz.edu.shop;

public class Validator {
    public boolean isValidEmail(String s) {
        return s != null && s.matches("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+$");
    }

    public boolean isValidPhone(String s) {
        return s != null && s.matches("^\\+7\\d{10}$");
    }
}
EOF

cat > src/test/java/$P/CartTest.java <<'EOF'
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
EOF

cat > src/test/java/$P/DiscountServiceTest.java <<'EOF'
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
EOF

cat > src/test/java/$P/OrderServiceTest.java <<'EOF'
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
EOF

cat > src/test/java/$P/ValidatorTest.java <<'EOF'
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
EOF

cat > src/test/java/$P/OrderFlowIT.java <<'EOF'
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
EOF

echo "Дайын. Тексеру: mvn -q -Psmoke test"
