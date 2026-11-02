package cn.edu.poetry;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertTrue;

class PoetryApplicationTests {
    @Test
    void javaRuntimeIsSupported() {
        String version = System.getProperty("java.specification.version");
        assertTrue("1.8".equals(version) || Integer.parseInt(version) >= 8);
    }
}
