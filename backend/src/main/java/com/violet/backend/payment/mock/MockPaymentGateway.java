package com.violet.backend.payment.mock;

public interface MockPaymentGateway {
    MockPaymentDtos.Session createSession(Integer amount, String productName);
    MockPaymentDtos.Session getSession(String sessionId);
    MockPaymentDtos.Capture capture(String sessionId);
    MockPaymentDtos.Refund createRefund(String sessionId, Integer amount, Integer taxFreeAmount, Integer vat, String reason);
}
