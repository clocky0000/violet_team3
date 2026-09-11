package com.violet.backend.payment.mock;

import com.violet.backend.payment.gateway.PaymentGatewayDtos;
import com.violet.backend.payment.gateway.PaymentProvider;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class MockPaymentGatewayTest {
    private MockPaymentGateway gateway;

    @BeforeEach
    void setUp() {
        gateway = new MockPaymentGateway();
    }

    @Test
    void createsSessionWithSameAccountingContractAsPoint3() {
        PaymentGatewayDtos.Session session = gateway.createSession(11_000, "상담 상품");

        assertThat(gateway.provider()).isEqualTo(PaymentProvider.MOCK);
        assertThat(session.id()).startsWith("mock-session-");
        assertThat(session.status()).isEqualTo("created");
        assertThat(session.clientId()).isEqualTo("violet-mock");
        assertThat(session.amount()).isEqualTo(11_000);
        assertThat(session.currency()).isEqualTo("KRW");
        assertThat(session.supplyAmount()).isEqualTo(10_000);
        assertThat(session.taxFreeAmount()).isZero();
        assertThat(session.vat()).isEqualTo(1_000);
        assertThat(session.supplyAmount() + session.taxFreeAmount() + session.vat())
                .isEqualTo(session.amount());
        assertThat(session.taxationType()).isEqualTo("TAXABLE");
        assertThat(session.productName()).isEqualTo("상담 상품");
        assertThat(session.tradeOpt()).isEqualTo("GENERAL");
    }

    @Test
    void rejectsNonPositiveSessionAmount() {
        assertThatThrownBy(() -> gateway.createSession(0, "상담 상품"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("1원 이상");
    }

    @Test
    void capturesOnlyMockSessionAndReturnsTerminalContract() {
        String sessionId = gateway.createSession(22_000, "상담 상품").id();

        PaymentGatewayDtos.Capture capture = gateway.capture(sessionId);

        assertThat(capture.id()).isEqualTo(sessionId);
        assertThat(capture.status()).isEqualTo("captured");
        assertThat(capture.outcome()).isNotNull();
        assertThat(capture.outcome().code()).isEqualTo("MOCK_PAYMENT_CAPTURED");
        assertThat(capture.outcome().message()).isNotBlank();
        assertThatCodeIsIsoInstant(capture.committedAt());
        assertThatThrownBy(() -> gateway.capture("point3-session"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("모의 결제 세션");
    }

    @Test
    void createsDeterministicCompletedRefundForIdempotencyKey() {
        String sessionId = gateway.createSession(22_000, "상담 상품").id();

        PaymentGatewayDtos.Refund first = gateway.createRefund(
                sessionId, "refund-key-1", 11_000, 0, 1_000, "고객 취소");
        PaymentGatewayDtos.Refund retried = gateway.createRefund(
                sessionId, "refund-key-1", 11_000, 0, 1_000, "고객 취소");

        assertThat(first.id()).isEqualTo(retried.id()).isEqualTo("mock-refund-key-1");
        assertThat(first.paymentSessionId()).isEqualTo(sessionId);
        assertThat(first.status()).isEqualTo("completed");
        assertThat(first.amount()).isEqualTo(11_000);
        assertThat(first.currency()).isEqualTo("KRW");
        assertThat(first.taxFreeAmount()).isZero();
        assertThat(first.vat()).isEqualTo(1_000);
        assertThat(first.fee()).isZero();
        assertThat(first.reason()).isEqualTo("고객 취소");
        assertThatCodeIsIsoInstant(first.createdAt());
        assertThatCodeIsIsoInstant(first.updatedAt());
    }

    @Test
    void rejectsRefundForNonMockSessionOrNonPositiveAmount() {
        assertThatThrownBy(() -> gateway.createRefund(
                "point3-session", "refund-key", 1_000, 0, 91, "취소"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("모의 결제 세션");

        assertThatThrownBy(() -> gateway.createRefund(
                "mock-session-valid", "refund-key", 0, 0, 0, "취소"))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("1원 이상");
    }

    private void assertThatCodeIsIsoInstant(String value) {
        assertThat(value).isNotBlank();
        assertThat(Instant.parse(value)).isNotNull();
    }
}
