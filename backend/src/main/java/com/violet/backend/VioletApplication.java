package com.violet.backend;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;

@SpringBootApplication
@ConfigurationPropertiesScan
public class VioletApplication {
    public static void main(String[] args) {
        String timezone = System.getenv().getOrDefault("APP_TIMEZONE", "Asia/Seoul");
        java.util.TimeZone.setDefault(java.util.TimeZone.getTimeZone(java.time.ZoneId.of(timezone)));
        SpringApplication.run(VioletApplication.class, args);
    }
}
