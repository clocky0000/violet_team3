package com.violet.backend.payment.gateway;

public enum PaymentProvider {
    MOCK,
    POINT3;

    public String apiValue() {
        return name().toLowerCase(java.util.Locale.ROOT);
    }
}
