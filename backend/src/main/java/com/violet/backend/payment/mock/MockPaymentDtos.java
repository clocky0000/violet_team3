package com.violet.backend.payment.mock;

public final class MockPaymentDtos {
    private MockPaymentDtos() {}
    public record Session(String id, String status, String clientId, Integer amount, String currency, Integer supplyAmount, Integer taxFreeAmount, Integer vat, String taxationType, String productName, String tradeOpt) {}
    public record Capture(String id, String status, Outcome outcome) {}
    public record Outcome(String code, String message) {}
    public record Refund(String id, String status, Integer amount, Integer taxFreeAmount, Integer vat, Integer fee, String reason) {}
}
