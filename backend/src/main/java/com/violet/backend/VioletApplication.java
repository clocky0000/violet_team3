package com.violet.backend;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.ConfigurationPropertiesScan;

@SpringBootApplication
@ConfigurationPropertiesScan
public class VioletApplication {
    public static void main(String[] args) {
        SpringApplication.run(VioletApplication.class, args);
    }
}
