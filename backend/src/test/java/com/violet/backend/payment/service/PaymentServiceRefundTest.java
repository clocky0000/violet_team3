package com.violet.backend.payment.service;

import com.violet.backend.payment.domain.Payment;
import com.violet.backend.payment.domain.PaymentRefund;
import com.violet.backend.customer.repository.CustomerRepository;
import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.gateway.PaymentGatewayRegistry;
import com.violet.backend.payment.gateway.PaymentProvider;
import com.violet.backend.payment.mock.MockPaymentGateway;
import com.violet.backend.payment.repository.PaymentRefundRepository;
import com.violet.backend.payment.repository.PaymentRepository;
import com.violet.backend.reservation.ReservationAccessService;
import com.violet.backend.reservation.repository.ProductOptionRepository;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.TransactionStatus;
import org.springframework.transaction.support.SimpleTransactionStatus;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class PaymentServiceRefundTest {
    @Test
    void commitsRefundIntentBeforeAutomaticMockRefundAndMarksPaymentRefunded() {
        PaymentRepository payments = mock(PaymentRepository.class);
        PaymentRefundRepository refunds = mock(PaymentRefundRepository.class);
        PaymentGatewayRegistry gateways = mock(PaymentGatewayRegistry.class);
        CountingTransactionManager transactions = new CountingTransactionManager();
        List<PaymentRefund> storedRefunds = new ArrayList<>();

        Payment payment = Payment.created(42L, PaymentProvider.MOCK, "mock-session-42",
                "violet-mock", "상담 상품", 11_000);
        ReflectionTestUtils.setField(payment, "paymentId", 7L);
        payment.applySession("violet-mock", 10_000, 1_000, 0, "TAXABLE", "GENERAL");
        payment.captured("MOCK_PAYMENT_CAPTURED", "완료");

        when(payments.findById(7L)).thenReturn(Optional.of(payment));
        when(payments.findByIdForUpdate(7L)).thenReturn(Optional.of(payment));
        when(payments.save(any(Payment.class))).thenAnswer(invocation -> invocation.getArgument(0));
        when(refunds.findByPaymentIdOrderByRequestedAtDesc(7L))
                .thenAnswer(invocation -> List.copyOf(storedRefunds));
        when(refunds.findTopByPaymentIdAndStatusOrderByRequestedAtDesc(7L, "처리중"))
                .thenAnswer(invocation -> storedRefunds.stream()
                        .filter(item -> "처리중".equals(item.getStatus())).findFirst());
        when(refunds.saveAndFlush(any(PaymentRefund.class))).thenAnswer(invocation -> {
            PaymentRefund refund = invocation.getArgument(0);
            ReflectionTestUtils.setField(refund, "refundId", 99L);
            storedRefunds.add(refund);
            return refund;
        });
        when(refunds.findById(99L)).thenAnswer(invocation -> storedRefunds.stream().findFirst());
        when(refunds.save(any(PaymentRefund.class))).thenAnswer(invocation -> invocation.getArgument(0));

        MockPaymentGateway delegate = new MockPaymentGateway();
        MockPaymentGateway gateway = new MockPaymentGateway() {
            @Override
            public com.violet.backend.payment.gateway.PaymentGatewayDtos.Refund createRefund(
                    String sessionId, String key, Integer amount, Integer taxFreeAmount, Integer vat, String reason) {
                assertThat(transactions.commits).as("외부 환불 전 저장된 환불 의도").isEqualTo(1);
                return delegate.createRefund(sessionId, key, amount, taxFreeAmount, vat, reason);
            }
        };
        when(gateways.gateway(PaymentProvider.MOCK)).thenReturn(gateway);

        PaymentService service = new PaymentService(payments, refunds,
                mock(ReservationRepository.class), mock(CustomerRepository.class), mock(ProductRepository.class),
                mock(ProductOptionRepository.class), gateways, mock(ReservationAccessService.class), transactions);

        PaymentDtos.RefundResponse response = service.refundFull(7L, "셀러 예약 거절");

        assertThat(response.status()).isEqualTo("완료");
        assertThat(response.amount()).isEqualTo(11_000);
        assertThat(response.vat()).isEqualTo(1_000);
        assertThat(response.providerRefundId()).startsWith("mock-refund-");
        assertThat(payment.getStatus()).isEqualTo("환불완료");
        assertThat(storedRefunds).hasSize(1);
        assertThat(transactions.commits).isEqualTo(2);
    }

    private static final class CountingTransactionManager implements PlatformTransactionManager {
        private int commits;

        @Override
        public TransactionStatus getTransaction(TransactionDefinition definition) {
            return new SimpleTransactionStatus();
        }

        @Override
        public void commit(TransactionStatus status) {
            commits++;
        }

        @Override
        public void rollback(TransactionStatus status) {
        }
    }
}
