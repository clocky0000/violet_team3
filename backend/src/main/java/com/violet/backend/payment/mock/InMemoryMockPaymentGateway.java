package com.violet.backend.payment.mock;

import org.springframework.stereotype.Component;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Component
public class InMemoryMockPaymentGateway implements MockPaymentGateway {
    private final Map<String, MockPaymentDtos.Session> sessions = new ConcurrentHashMap<>();

    @Override
    public MockPaymentDtos.Session createSession(Integer amount, String productName) {
        String id = "mock-session-" + UUID.randomUUID();
        MockPaymentDtos.Session session = new MockPaymentDtos.Session(id, "created", "violet-mock", amount, "KRW", amount, 0, 0, "TAXABLE", productName, "GENERAL");
        sessions.put(id, session);
        return session;
    }

    @Override public MockPaymentDtos.Session getSession(String sessionId) { return sessions.get(sessionId); }

    @Override public MockPaymentDtos.Capture capture(String sessionId) {
        if (!sessionId.startsWith("mock-session-")) return null;
        return new MockPaymentDtos.Capture(sessionId, "captured", new MockPaymentDtos.Outcome("PAYMENT_CAPTURED", "모의 결제가 완료되었습니다."));
    }

    @Override public MockPaymentDtos.Refund createRefund(String sessionId, Integer amount, Integer taxFreeAmount, Integer vat, String reason) {
        if (!sessionId.startsWith("mock-session-")) return null;
        return new MockPaymentDtos.Refund("mock-refund-" + UUID.randomUUID(), "completed", amount, taxFreeAmount, vat, 0, reason);
    }
}
