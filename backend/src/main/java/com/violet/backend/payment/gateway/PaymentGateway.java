package com.violet.backend.payment.gateway;

public interface PaymentGateway {
    PaymentProvider provider();
    default void validateConfiguration() {}
    PaymentGatewayDtos.Session createSession(Integer amount, String productName);
    PaymentGatewayDtos.Session getSession(String sessionId);
    PaymentGatewayDtos.Capture capture(String sessionId);
    PaymentGatewayDtos.Refund createRefund(String sessionId, String idempotencyKey, Integer amount,
                                           Integer taxFreeAmount, Integer vat, String reason);
    PaymentGatewayDtos.RefundStatus getRefundStatus(String sessionId);
    PaymentGatewayDtos.RefundStatus resumeRefund(String sessionId);
}
