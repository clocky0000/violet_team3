package com.violet.backend.payment.gateway;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

import java.util.List;

public final class PaymentGatewayDtos {
    private PaymentGatewayDtos() {}

    @JsonIgnoreProperties(ignoreUnknown = true)
    public record Session(String id, String status, String clientId, Integer amount, String currency,
                          Integer supplyAmount, Integer taxFreeAmount, Integer vat, String taxationType,
                          String productName, String displayMerchantName, String tradeOpt, String payerId,
                          String createdAt, String updatedAt) {}

    @JsonIgnoreProperties(ignoreUnknown = true)
    public record Capture(String id, String status, Outcome outcome, String committedAt) {}

    @JsonIgnoreProperties(ignoreUnknown = true)
    public record Outcome(String type, String code, String message) {}

    @JsonIgnoreProperties(ignoreUnknown = true)
    public record Refund(String id, String paymentSessionId, String clientId, String productName, String status,
                         Integer amount, String currency, Integer taxFreeAmount, Integer vat, Integer fee,
                         String reason, String createdAt, String updatedAt) {}

    @JsonIgnoreProperties(ignoreUnknown = true)
    public record RefundStatus(String paymentSessionId, String clientId, String status, Integer originalAmount,
                               String currency, Integer refundableAmount, String productName,
                               Boolean canCreateRefund, List<RefundEntry> refunds) {
        public List<RefundEntry> safeRefunds() {
            return refunds == null ? List.of() : refunds;
        }
    }

    @JsonIgnoreProperties(ignoreUnknown = true)
    public record RefundEntry(String id, String status, Integer amount, String currency, Integer taxFreeAmount,
                              Integer vat, Integer fee, String reason, Failure failure,
                              String createdAt, String updatedAt) {}

    @JsonIgnoreProperties(ignoreUnknown = true)
    public record Failure(String code, String message) {}
}
