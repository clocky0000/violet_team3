package com.violet.backend.payment.service;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.notification.NotificationService;
import com.violet.backend.notification.repository.NotificationRepository;
import com.violet.backend.payment.domain.Payment;
import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.gateway.PaymentProvider;
import com.violet.backend.payment.repository.PaymentRepository;
import com.violet.backend.reservation.CustomerReservationService;
import com.violet.backend.reservation.SellerReservationService;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.domain.ReservationChangeRequest;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ReservationChangeRequestRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
import com.violet.backend.seller.repository.HolidayRepository;
import com.violet.backend.seller.repository.WeeklyScheduleRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InOrder;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.util.ReflectionTestUtils;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.spy;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class SellerReservationServiceRefundTest {
    private static final long SELLER_ID = 11L;
    private static final long RESERVATION_ID = 42L;
    private static final long PAYMENT_ID = 77L;
    private static final long CHANGE_REQUEST_ID = 88L;
    private static final int PAYMENT_AMOUNT = 11_000;
    private static final String REJECT_REASON = "상담 일정 조정";
    private static final String REFUND_REASON = "셀러 예약 거절: " + REJECT_REASON;

    @Mock
    private ReservationRepository reservations;
    @Mock
    private ReservationChangeRequestRepository changes;
    @Mock
    private ProductRepository products;
    @Mock
    private WeeklyScheduleRepository schedules;
    @Mock
    private HolidayRepository holidays;
    @Mock
    private PaymentRepository payments;
    @Mock
    private CustomerReservationService customerReservations;
    @Mock
    private PaymentService paymentService;
    @Mock
    private NotificationService notifications;
    @Mock
    private NotificationRepository notificationRepository;

    private SellerReservationService service;

    @BeforeEach
    void setUp() {
        service = new SellerReservationService(
                reservations, changes, products, schedules, holidays, payments,
                customerReservations, paymentService, notifications, notificationRepository, true);
    }

    @Test
    void rejectsPendingReservationAfterFullRefundCompletes() {
        Reservation reservation = pendingReservation();
        Payment payment = completedPayment();

        when(reservations.findByIdForUpdate(RESERVATION_ID)).thenReturn(Optional.of(reservation));
        when(paymentService.findPaymentForReservation(RESERVATION_ID)).thenReturn(payment);
        when(paymentService.refundFull(PAYMENT_ID, REFUND_REASON)).thenReturn(refundResponse("완료"));

        service.reject(SELLER_ID, RESERVATION_ID, REJECT_REASON);

        assertThat(reservation.getStatus()).isEqualTo("거절");
        assertThat(reservation.getRejectedReason()).isEqualTo(REJECT_REASON);
        assertThat(reservation.getRejectedAt()).isNotNull();
        InOrder refundThenReject = inOrder(paymentService, reservation);
        refundThenReject.verify(paymentService).refundFull(PAYMENT_ID, REFUND_REASON);
        refundThenReject.verify(reservation).reject(REJECT_REASON);
        verify(notifications).rejectedWithRefund(reservation, PAYMENT_AMOUNT, REJECT_REASON);
        verify(notifications, never()).rejected(reservation);
    }

    @Test
    void keepsPendingReservationWhenFullRefundIsStillProcessing() {
        Reservation reservation = pendingReservation();
        Payment payment = completedPayment();

        when(reservations.findByIdForUpdate(RESERVATION_ID)).thenReturn(Optional.of(reservation));
        when(paymentService.findPaymentForReservation(RESERVATION_ID)).thenReturn(payment);
        when(paymentService.refundFull(PAYMENT_ID, REFUND_REASON)).thenReturn(refundResponse("처리중"));

        assertThatThrownBy(() -> service.reject(SELLER_ID, RESERVATION_ID, REJECT_REASON))
                .isInstanceOf(BadRequestException.class)
                .hasMessage("자동 환불에 실패하여 예약을 거절하지 못했습니다.");

        assertThat(reservation.getStatus()).isEqualTo("승인대기");
        assertThat(reservation.getRejectedReason()).isNull();
        assertThat(reservation.getRejectedAt()).isNull();
        verify(reservation, never()).reject(anyString());
        verifyNoInteractions(notifications);
        verify(customerReservations, never()).toView(reservation);
    }

    @Test
    void approvesConfirmedReservationCancellationOnlyAfterFullRefundCompletes() {
        Reservation reservation = confirmedReservation();
        ReservationChangeRequest request = cancellationRequest();
        Payment payment = completedPayment();
        String decisionReason = "고객 요청 확인";
        String refundReason = "고객 취소 승인: " + decisionReason;

        when(changes.findByIdForUpdate(CHANGE_REQUEST_ID)).thenReturn(Optional.of(request));
        when(reservations.findByIdForUpdate(RESERVATION_ID)).thenReturn(Optional.of(reservation));
        when(paymentService.findPaymentForReservation(RESERVATION_ID)).thenReturn(payment);
        when(paymentService.refundFull(PAYMENT_ID, refundReason)).thenReturn(refundResponse("완료", refundReason));
        when(reservations.findById(RESERVATION_ID)).thenReturn(Optional.of(reservation));
        when(payments.findTopByReservationIdOrderByCreatedAtDesc(RESERVATION_ID)).thenReturn(Optional.of(payment));

        var response = service.decideCancellation(SELLER_ID, CHANGE_REQUEST_ID, "승인", decisionReason);

        assertThat(reservation.getStatus()).isEqualTo("고객취소");
        assertThat(request.getStatus()).isEqualTo("승인");
        assertThat(response.refund().status()).isEqualTo("완료");
        verify(paymentService).refundFull(PAYMENT_ID, refundReason);
        verify(notifications).cancelledWithRefund(reservation, PAYMENT_AMOUNT, decisionReason);
    }

    @Test
    void keepsConfirmedCancellationRequestPendingWhileFullRefundIsProcessing() {
        Reservation reservation = confirmedReservation();
        ReservationChangeRequest request = cancellationRequest();
        Payment payment = completedPayment();
        String decisionReason = "고객 요청 확인";
        String refundReason = "고객 취소 승인: " + decisionReason;

        when(changes.findByIdForUpdate(CHANGE_REQUEST_ID)).thenReturn(Optional.of(request));
        when(reservations.findByIdForUpdate(RESERVATION_ID)).thenReturn(Optional.of(reservation));
        when(paymentService.findPaymentForReservation(RESERVATION_ID)).thenReturn(payment);
        when(paymentService.refundFull(PAYMENT_ID, refundReason)).thenReturn(refundResponse("처리중", refundReason));

        assertThatThrownBy(() -> service.decideCancellation(
                SELLER_ID, CHANGE_REQUEST_ID, "승인", decisionReason))
                .isInstanceOf(BadRequestException.class)
                .hasMessage("자동 환불에 실패하여 취소를 승인하지 못했습니다.");

        assertThat(reservation.getStatus()).isEqualTo("예약확정");
        assertThat(request.getStatus()).isEqualTo("요청");
        verify(paymentService).refundFull(PAYMENT_ID, refundReason);
        verifyNoInteractions(notifications);
    }

    private Reservation pendingReservation() {
        Reservation reservation = Reservation.create(
                1L, SELLER_ID, 21L, 31L, "VLT-TEST-ORDER", "고객", "전화",
                "010-1234-5678", "010-1234-5678", LocalDate.now().plusDays(1),
                LocalTime.of(10, 0), (short) 30, null, null, null, null, null, null, null);
        ReflectionTestUtils.setField(reservation, "reservationId", RESERVATION_ID);
        reservation.paymentCompleted();
        return spy(reservation);
    }

    private Reservation confirmedReservation() {
        Reservation reservation = pendingReservation();
        reservation.approve();
        return reservation;
    }

    private ReservationChangeRequest cancellationRequest() {
        ReservationChangeRequest request = ReservationChangeRequest.create(
                RESERVATION_ID, "취소", null, null, "고객 일정 변경");
        ReflectionTestUtils.setField(request, "id", CHANGE_REQUEST_ID);
        return request;
    }

    private Payment completedPayment() {
        Payment payment = Payment.created(
                RESERVATION_ID, PaymentProvider.MOCK, "mock-session-77", "violet-mock", "30분 상담", PAYMENT_AMOUNT);
        ReflectionTestUtils.setField(payment, "paymentId", PAYMENT_ID);
        payment.applySession("violet-mock", 10_000, 1_000, 0, "TAXABLE", "GENERAL");
        payment.captured("MOCK_PAYMENT_CAPTURED", "모의 결제 완료");
        return payment;
    }

    private PaymentDtos.RefundResponse refundResponse(String status) {
        return refundResponse(status, REFUND_REASON);
    }

    private PaymentDtos.RefundResponse refundResponse(String status, String reason) {
        LocalDateTime now = LocalDateTime.now();
        return new PaymentDtos.RefundResponse(
                91L, PAYMENT_ID, "mock-refund-91", PAYMENT_AMOUNT, 1_000, 0, 0,
                reason, status, null, null, now, "완료".equals(status) ? now : null);
    }
}
