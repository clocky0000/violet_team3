package com.violet.backend.payment.mock;

import com.violet.backend.payment.gateway.PaymentGateway;
import com.violet.backend.payment.gateway.PaymentGatewayDtos;
import com.violet.backend.payment.gateway.PaymentProvider;
import org.springframework.stereotype.Component;

import java.util.UUID;

@Component
public class MockPaymentGateway implements PaymentGateway {
    private static final String SESSION_PREFIX = "mock-session-";

    @Override
    public PaymentProvider provider() {
        return PaymentProvider.MOCK;
    }

    @Override
    public PaymentGatewayDtos.Session createSession(Integer amount, String productName) {
        if (amount == null || amount <= 0) throw new IllegalArgumentException("결제 금액은 1원 이상이어야 합니다.");
        int vat = (amount + 5) / 11;
        return new PaymentGatewayDtos.Session(
                SESSION_PREFIX + UUID.randomUUID(), "created", "violet-mock", amount, "KRW",
                amount - vat, 0, vat, "TAXABLE", productName, productName, "GENERAL", null,
                java.time.Instant.now().toString(), java.time.Instant.now().toString());
    }

    @Override
    public PaymentGatewayDtos.Session getSession(String sessionId) {
        requireMockSession(sessionId);
        return null;
    }

    @Override
    public PaymentGatewayDtos.Capture capture(String sessionId) {
        requireMockSession(sessionId);
        return new PaymentGatewayDtos.Capture(sessionId, "captured",
                new PaymentGatewayDtos.Outcome("succeeded", "MOCK_PAYMENT_CAPTURED", "모의 결제가 완료되었습니다."),
                java.time.Instant.now().toString());
    }

    @Override
    public PaymentGatewayDtos.Refund createRefund(String sessionId, String idempotencyKey, Integer amount,
                                                  Integer taxFreeAmount, Integer vat, String reason) {
        requireMockSession(sessionId);
        if (amount == null || amount <= 0) throw new IllegalArgumentException("환불 금액은 1원 이상이어야 합니다.");
        return new PaymentGatewayDtos.Refund(
                "mock-" + idempotencyKey, sessionId, "violet-mock", null, "completed",
                amount, "KRW", taxFreeAmount, vat, 0, reason,
                java.time.Instant.now().toString(), java.time.Instant.now().toString());
    }

    @Override
    public PaymentGatewayDtos.RefundStatus getRefundStatus(String sessionId) {
        requireMockSession(sessionId);
        return null;
    }

    @Override
    public PaymentGatewayDtos.RefundStatus resumeRefund(String sessionId) {
        requireMockSession(sessionId);
        return null;
    }

    private void requireMockSession(String sessionId) {
        if (sessionId == null || !sessionId.startsWith(SESSION_PREFIX)) {
            throw new IllegalArgumentException("올바른 모의 결제 세션이 아닙니다.");
        }
    }
}
