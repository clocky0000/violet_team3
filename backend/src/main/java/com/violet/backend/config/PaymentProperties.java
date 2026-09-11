package com.violet.backend.config;

import com.violet.backend.payment.gateway.PaymentProvider;
import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "payment")
public record PaymentProperties(PaymentProvider mode) {
    public PaymentProperties {
        if (mode == null) mode = PaymentProvider.MOCK;
    }
}
