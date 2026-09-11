package com.violet.backend.payment.service;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.customer.domain.Customer;
import com.violet.backend.payment.domain.Payment;
import com.violet.backend.payment.domain.PaymentRefund;
import com.violet.backend.customer.repository.CustomerRepository;
import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.gateway.PaymentGateway;
import com.violet.backend.payment.gateway.PaymentGatewayDtos;
import com.violet.backend.payment.gateway.PaymentGatewayException;
import com.violet.backend.payment.gateway.PaymentGatewayRegistry;
import com.violet.backend.payment.gateway.PaymentProvider;
import com.violet.backend.payment.repository.PaymentRefundRepository;
import com.violet.backend.payment.repository.PaymentRepository;
import com.violet.backend.reservation.ReservationAccessService;
import com.violet.backend.reservation.domain.Product;
import com.violet.backend.reservation.domain.Reservation;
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
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class PaymentServiceRecoveryTest {
    private static final long CUSTOMER_ID = 3L;
    private static final long RESERVATION_ID = 42L;
    private static final long PAYMENT_ID = 7L;
    private static final int AMOUNT = 11_000;
    private static final String SESSION_ID = "ps_123";

    @Test
    void returnsStoredPayerIdForReturningCustomerSession() {
        PaymentRepository payments = mock(PaymentRepository.class);
        PaymentRefundRepository refunds = mock(PaymentRefundRepository.class);
        ReservationRepository reservations = mock(ReservationRepository.class);
        CustomerRepository customers = mock(CustomerRepository.class);
        ProductRepository products = mock(ProductRepository.class);
        PaymentGatewayRegistry gateways = mock(PaymentGatewayRegistry.class);
        PaymentGateway gateway = mock(PaymentGateway.class);

        Customer customer = Customer.create("01012345678");
        customer.updateP3PayerId("payer_saved");
        Reservation reservation = reservation();
        Product product = Product.create(1L, "시간제", "상담 상품", AMOUNT, (short) 30,
                null, null);
        PaymentGatewayDtos.Session session = new PaymentGatewayDtos.Session(
                SESSION_ID, "created", "client_123", AMOUNT, "KRW",
                10_000, 0, 1_000, "TAXABLE", "상담 상품", "바이올렛", "GENERAL", null,
                "2026-09-10T00:00:00Z", "2026-09-10T00:00:00Z");

        when(reservations.findByIdForUpdate(RESERVATION_ID)).thenReturn(Optional.of(reservation));
        when(payments.findLatestPaymentId(RESERVATION_ID)).thenReturn(Optional.empty());
        when(products.findById(9L)).thenReturn(Optional.of(product));
        when(customers.findById(CUSTOMER_ID)).thenReturn(Optional.of(customer));
        when(gateways.activeGateway()).thenReturn(gateway);
        when(gateway.provider()).thenReturn(PaymentProvider.POINT3);
        when(gateway.createSession(AMOUNT, "상담 상품")).thenReturn(session);
        when(payments.save(any(Payment.class))).thenAnswer(invocation -> invocation.getArgument(0));

        PaymentService service = new PaymentService(
                payments, refunds, reservations, customers, products,
                mock(ProductOptionRepository.class), gateways, mock(ReservationAccessService.class),
                new NoOpTransactionManager());

        PaymentDtos.PaymentResponse response = service.createSession(
                new PaymentDtos.CreateSessionRequest(RESERVATION_ID), "reservation-token");

        assertThat(response.payerId()).isEqualTo("payer_saved");
        assertThat(response.clientCheckoutRequired()).isTrue();
    }

    @Test
    void storesProviderVerifiedPayerIdOnCustomerAfterCapture() {
        Fixture fixture = fixture(point3Payment());
        when(fixture.gateway.getSession(SESSION_ID)).thenReturn(session("committed"));
        when(fixture.gateway.capture(SESSION_ID)).thenReturn(new PaymentGatewayDtos.Capture(
                SESSION_ID, "captured",
                new PaymentGatewayDtos.Outcome("succeeded", "PAYMENT_CAPTURED", "완료"),
                "2026-09-10T00:00:00Z"));

        PaymentDtos.PaymentResponse response = fixture.service.capture(PAYMENT_ID,
                new PaymentDtos.CaptureRequest(SESSION_ID, "payer_123"), "reservation-token");

        assertThat(response.status()).isEqualTo("결제완료");
        assertThat(fixture.reservation.getStatus()).isEqualTo("승인대기");
        assertThat(fixture.customer.getP3PayerId()).isEqualTo("payer_123");
        verify(fixture.customers).save(fixture.customer);
    }

    @Test
    void callsCaptureWhenProviderSessionAlreadyReportsProcessing() {
        Fixture fixture = fixture(point3Payment());
        when(fixture.gateway.getSession(SESSION_ID)).thenReturn(session("processing"));
        when(fixture.gateway.capture(SESSION_ID)).thenReturn(new PaymentGatewayDtos.Capture(
                SESSION_ID, "processing",
                new PaymentGatewayDtos.Outcome("processing", "PAYMENT_CAPTURE_PROCESSING", "승인 처리 중"),
                "2026-09-10T00:00:00Z"));

        PaymentDtos.PaymentResponse response = fixture.service.capture(PAYMENT_ID,
                new PaymentDtos.CaptureRequest(SESSION_ID, "payer_123"), "reservation-token");

        assertThat(response.status()).isEqualTo("처리중");
        assertThat(response.outcomeCode()).isEqualTo("PAYMENT_CAPTURE_PROCESSING");
        verify(fixture.gateway).capture(SESSION_ID);
    }

    @Test
    void rejectsPoint3CaptureWhenSuccessCallbackPayerIdIsMissing() {
        Fixture fixture = fixture(point3Payment());
        when(fixture.gateway.getSession(SESSION_ID)).thenReturn(session("committed"));

        assertThatThrownBy(() -> fixture.service.capture(PAYMENT_ID,
                new PaymentDtos.CaptureRequest(SESSION_ID, null), "reservation-token"))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("payerId");

        verify(fixture.gateway, never()).capture(any());
    }

    @Test
    void rejectsCaptureWhenReturningCustomerPayerIdChanges() {
        Fixture fixture = fixture(point3Payment());
        fixture.customer.updateP3PayerId("payer_saved");
        fixture.payment.updatePayerId("payer_saved");
        when(fixture.gateway.getSession(SESSION_ID)).thenReturn(session("committed"));

        assertThatThrownBy(() -> fixture.service.capture(PAYMENT_ID,
                new PaymentDtos.CaptureRequest(SESSION_ID, "payer_123"), "reservation-token"))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("저장된 결제자");

        assertThat(fixture.customer.getP3PayerId()).isEqualTo("payer_saved");
        verify(fixture.gateway, never()).capture(any());
        verify(fixture.customers, never()).save(any());
    }

    @Test
    void doesNotOverwriteStoredCustomerPayerIdWhenCapturedSessionDiffers() {
        Fixture fixture = fixture(point3Payment());
        fixture.customer.updateP3PayerId("payer_saved");
        when(fixture.gateway.getSession(SESSION_ID)).thenReturn(session("captured"));

        PaymentDtos.PaymentResponse response = fixture.service.getPayment(PAYMENT_ID, "reservation-token");

        assertThat(response.status()).isEqualTo("결제완료");
        assertThat(response.payerId()).isEqualTo("payer_123");
        assertThat(fixture.customer.getP3PayerId()).isEqualTo("payer_saved");
        verify(fixture.customers, never()).save(any());
    }

    @Test
    void movesReservationToApprovalPendingAfterMockCapture() {
        Fixture fixture = fixture(mockPayment());
        when(fixture.gateway.capture(SESSION_ID)).thenReturn(new PaymentGatewayDtos.Capture(
                SESSION_ID, "captured",
                new PaymentGatewayDtos.Outcome("succeeded", "MOCK_PAYMENT_CAPTURED", "완료"),
                "2026-09-10T00:00:00Z"));

        PaymentDtos.PaymentResponse response = fixture.service.capture(PAYMENT_ID,
                new PaymentDtos.CaptureRequest(SESSION_ID, null), "reservation-token");

        assertThat(response.status()).isEqualTo("결제완료");
        assertThat(fixture.reservation.getStatus()).isEqualTo("승인대기");
    }

    @Test
    void retriesIdempotentCaptureWhenAStartedCaptureStillReportsCommitted() {
        Fixture fixture = fixture(point3Payment());
        fixture.payment.processing("POINT3_NETWORK_ERROR", "결제 승인 결과를 확인하는 중입니다.");
        when(fixture.gateway.getSession(SESSION_ID)).thenReturn(session("committed"));
        when(fixture.gateway.capture(SESSION_ID)).thenReturn(new PaymentGatewayDtos.Capture(
                SESSION_ID, "captured",
                new PaymentGatewayDtos.Outcome("succeeded", "PAYMENT_CAPTURED", "완료"),
                "2026-09-10T00:00:00Z"));

        PaymentDtos.PaymentResponse response = fixture.service.getPayment(PAYMENT_ID, "reservation-token");

        assertThat(response.status()).isEqualTo("결제완료");
        assertThat(response.outcomeCode()).isEqualTo("PAYMENT_CAPTURED");
        verify(fixture.gateway).capture(SESSION_ID);
    }

    @Test
    void retriesIdempotentCaptureWhenAStartedCaptureStillReportsProcessing() {
        Fixture fixture = fixture(point3Payment());
        fixture.payment.processing("PAYMENT_CAPTURE_PROCESSING", "P3 결제가 처리 중입니다.");
        when(fixture.gateway.getSession(SESSION_ID)).thenReturn(session("processing"));
        when(fixture.gateway.capture(SESSION_ID)).thenReturn(new PaymentGatewayDtos.Capture(
                SESSION_ID, "captured",
                new PaymentGatewayDtos.Outcome("succeeded", "PAYMENT_CAPTURED", "완료"),
                "2026-09-10T00:00:00Z"));

        PaymentDtos.PaymentResponse response = fixture.service.getPayment(PAYMENT_ID, "reservation-token");

        assertThat(response.status()).isEqualTo("결제완료");
        assertThat(response.outcomeCode()).isEqualTo("PAYMENT_CAPTURED");
        verify(fixture.gateway).capture(SESSION_ID);
    }

    @Test
    void doesNotCaptureCommittedSessionBeforeCaptureWasRequested() {
        Fixture fixture = fixture(point3Payment());
        when(fixture.gateway.getSession(SESSION_ID)).thenReturn(session("committed"));

        PaymentDtos.PaymentResponse response = fixture.service.getPayment(PAYMENT_ID, "reservation-token");

        assertThat(response.status()).isEqualTo("생성");
        assertThat(response.outcomeCode()).isEqualTo("PAYMENT_CAPTURE_READY");
        verify(fixture.gateway, never()).capture(any());
    }

    @Test
    void rejectsProviderSessionWhoseClientIdDoesNotMatchStoredPayment() {
        Fixture fixture = fixture(point3Payment());
        PaymentGatewayDtos.Session mismatched = new PaymentGatewayDtos.Session(
                SESSION_ID, "captured", "other_client", AMOUNT, "KRW",
                10_000, 0, 1_000, "TAXABLE", "상담 상품", "바이올렛", "GENERAL", "payer_123",
                "2026-09-10T00:00:00Z", "2026-09-10T00:00:00Z");
        when(fixture.gateway.getSession(SESSION_ID)).thenReturn(mismatched);

        assertThatThrownBy(() -> fixture.service.getPayment(PAYMENT_ID, "reservation-token"))
                .isInstanceOfSatisfying(PaymentGatewayException.class, exception ->
                        assertThat(exception.code()).isEqualTo("POINT3_CLIENT_MISMATCH"));

        assertThat(fixture.payment.getStatus()).isEqualTo("생성");
    }

    @Test
    void reconcilesProviderCapturedStateBeforeAutomaticCancellationLookup() {
        Fixture fixture = fixture(point3Payment());
        when(fixture.gateway.getSession(SESSION_ID)).thenReturn(session("captured"));

        Payment payment = fixture.service.findPaymentForReservation(RESERVATION_ID);

        assertThat(payment).isNotNull();
        assertThat(payment.getStatus()).isEqualTo("결제완료");
        verify(fixture.payments).findByIdForUpdate(PAYMENT_ID);
        verify(fixture.payments, never()).findById(PAYMENT_ID);
    }

    @Test
    void blocksAutomaticCancellationLookupWhenProviderStateIsUncertain() {
        Fixture fixture = fixture(point3Payment());
        when(fixture.gateway.getSession(SESSION_ID)).thenThrow(new PaymentGatewayException(
                "POINT3_NETWORK_ERROR", "P3 API 응답을 확인하지 못했습니다.", new IllegalStateException()));

        assertThatThrownBy(() -> fixture.service.findPaymentForReservation(RESERVATION_ID))
                .isInstanceOf(PaymentGatewayException.class)
                .hasMessageContaining("확인하지 못했습니다");

        assertThat(fixture.payment.getStatus()).isEqualTo("생성");
    }

    @Test
    void doesNotRegressStartedCaptureToCreatedOnStaleProviderRead() {
        Fixture fixture = fixture(point3Payment());
        fixture.payment.processing("POINT3_NETWORK_ERROR", "결제 승인 결과를 확인하는 중입니다.");
        when(fixture.gateway.getSession(SESSION_ID)).thenReturn(session("created"));

        PaymentDtos.PaymentResponse response = fixture.service.getPayment(PAYMENT_ID, "reservation-token");

        assertThat(response.status()).isEqualTo("처리중");
        assertThat(response.outcomeCode()).isEqualTo("PAYMENT_STATUS_UNKNOWN");
        verify(fixture.gateway, never()).capture(any());
    }

    @Test
    void storesSafeLocalMessageWhenProviderDefinitivelyRejectsRefund() {
        Payment payment = point3Payment();
        payment.captured("PAYMENT_CAPTURED", "완료");
        Fixture fixture = fixture(payment);
        List<PaymentRefund> stored = new ArrayList<>();
        when(fixture.gateway.getRefundStatus(SESSION_ID)).thenReturn(null);
        when(fixture.gateway.createRefund(any(), any(), any(), any(), any(), any()))
                .thenThrow(new PaymentGatewayException(400, "REFUND_REJECTED", "provider secret detail"));
        when(fixture.refunds.findByPaymentIdOrderByRequestedAtDesc(PAYMENT_ID))
                .thenAnswer(invocation -> List.copyOf(stored));
        when(fixture.refunds.findTopByPaymentIdAndStatusOrderByRequestedAtDesc(PAYMENT_ID, "처리중"))
                .thenAnswer(invocation -> stored.stream()
                        .filter(refund -> "처리중".equals(refund.getStatus())).findFirst());
        when(fixture.refunds.saveAndFlush(any(PaymentRefund.class))).thenAnswer(invocation -> {
            PaymentRefund refund = invocation.getArgument(0);
            ReflectionTestUtils.setField(refund, "refundId", 99L);
            stored.add(refund);
            return refund;
        });
        when(fixture.refunds.findById(99L)).thenAnswer(invocation -> stored.stream().findFirst());
        when(fixture.refunds.save(any(PaymentRefund.class))).thenAnswer(invocation -> invocation.getArgument(0));

        assertThatThrownBy(() -> fixture.service.refundFull(PAYMENT_ID, "고객 취소"))
                .isInstanceOf(PaymentGatewayException.class)
                .hasMessage("provider secret detail");

        assertThat(stored).singleElement().satisfies(refund -> {
            assertThat(refund.getStatus()).isEqualTo("실패");
            assertThat(refund.getFailureCode()).isEqualTo("REFUND_REJECTED");
            assertThat(refund.getFailureMessage())
                    .isEqualTo("결제 제공자에서 결제 취소 요청을 완료하지 못했습니다.")
                    .doesNotContain("provider secret detail");
        });
    }

    @Test
    void rejectsRefundStatusWhoseClientIdDoesNotMatchStoredPayment() {
        Payment payment = point3Payment();
        payment.captured("PAYMENT_CAPTURED", "완료");
        Fixture fixture = fixture(payment);
        when(fixture.gateway.getRefundStatus(SESSION_ID)).thenReturn(new PaymentGatewayDtos.RefundStatus(
                SESSION_ID, "other_client", "refundable", AMOUNT, "KRW", AMOUNT,
                "상담 상품", true, List.of()));

        assertThatThrownBy(() -> fixture.service.refundFull(PAYMENT_ID, "고객 취소"))
                .isInstanceOfSatisfying(PaymentGatewayException.class, exception ->
                        assertThat(exception.code()).isEqualTo("POINT3_CLIENT_MISMATCH"));

        verify(fixture.refunds, never()).saveAndFlush(any());
    }

    private Fixture fixture(Payment payment) {
        PaymentRepository payments = mock(PaymentRepository.class);
        PaymentRefundRepository refunds = mock(PaymentRefundRepository.class);
        ReservationRepository reservations = mock(ReservationRepository.class);
        CustomerRepository customers = mock(CustomerRepository.class);
        PaymentGatewayRegistry gateways = mock(PaymentGatewayRegistry.class);
        PaymentGateway gateway = mock(PaymentGateway.class);
        ReservationAccessService access = mock(ReservationAccessService.class);
        Customer customer = Customer.create("01012345678");
        Reservation reservation = reservation();

        when(payments.findReservationIdByPaymentId(PAYMENT_ID)).thenReturn(Optional.of(RESERVATION_ID));
        when(payments.findLatestPaymentId(RESERVATION_ID)).thenReturn(Optional.of(PAYMENT_ID));
        when(payments.findById(PAYMENT_ID)).thenReturn(Optional.of(payment));
        when(payments.findByIdForUpdate(PAYMENT_ID)).thenReturn(Optional.of(payment));
        when(payments.save(any(Payment.class))).thenAnswer(invocation -> invocation.getArgument(0));
        when(reservations.findByIdForUpdate(RESERVATION_ID)).thenReturn(Optional.of(reservation));
        when(reservations.findById(RESERVATION_ID)).thenReturn(Optional.of(reservation));
        when(customers.findById(CUSTOMER_ID)).thenReturn(Optional.of(customer));
        when(customers.save(any(Customer.class))).thenAnswer(invocation -> invocation.getArgument(0));
        when(gateways.gateway(payment.getProvider())).thenReturn(gateway);

        PaymentService service = new PaymentService(
                payments, refunds, reservations, customers, mock(ProductRepository.class),
                mock(ProductOptionRepository.class), gateways, access, new NoOpTransactionManager());
        return new Fixture(service, reservation, payment, payments, refunds, customers, customer, gateway);
    }

    private Reservation reservation() {
        Reservation reservation = Reservation.create(
                CUSTOMER_ID, 1L, 9L, null, "ORDER-1", "라임", "KAKAO", "lime",
                "01012345678", java.time.LocalDate.of(2026, 9, 20), java.time.LocalTime.of(14, 0),
                (short) 30, null, null, null, null, null, null, null);
        ReflectionTestUtils.setField(reservation, "reservationId", RESERVATION_ID);
        return reservation;
    }

    private Payment point3Payment() {
        Payment payment = Payment.created(
                RESERVATION_ID, PaymentProvider.POINT3, SESSION_ID, "client_123", "상담 상품", AMOUNT);
        ReflectionTestUtils.setField(payment, "paymentId", PAYMENT_ID);
        payment.applySession("client_123", 10_000, 1_000, 0, "TAXABLE", "GENERAL");
        return payment;
    }

    private Payment mockPayment() {
        Payment payment = Payment.created(
                RESERVATION_ID, PaymentProvider.MOCK, SESSION_ID, "violet-mock", "상담 상품", AMOUNT);
        ReflectionTestUtils.setField(payment, "paymentId", PAYMENT_ID);
        payment.applySession("violet-mock", 10_000, 1_000, 0, "TAXABLE", "GENERAL");
        return payment;
    }

    private PaymentGatewayDtos.Session session(String status) {
        return new PaymentGatewayDtos.Session(
                SESSION_ID, status, "client_123", AMOUNT, "KRW",
                10_000, 0, 1_000, "TAXABLE", "상담 상품", "바이올렛", "GENERAL", "payer_123",
                "2026-09-10T00:00:00Z", "2026-09-10T00:00:00Z");
    }

    private record Fixture(PaymentService service, Reservation reservation, Payment payment, PaymentRepository payments,
                           PaymentRefundRepository refunds, CustomerRepository customers,
                           Customer customer, PaymentGateway gateway) {}

    private static final class NoOpTransactionManager implements PlatformTransactionManager {
        @Override
        public TransactionStatus getTransaction(TransactionDefinition definition) {
            return new SimpleTransactionStatus();
        }

        @Override
        public void commit(TransactionStatus status) {}

        @Override
        public void rollback(TransactionStatus status) {}
    }
}
