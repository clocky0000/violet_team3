package com.violet.backend.payment.service;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.customer.repository.CustomerRepository;
import com.violet.backend.payment.domain.Payment;
import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.gateway.PaymentProvider;
import com.violet.backend.payment.repository.PaymentRepository;
import com.violet.backend.publicapi.PublicDtos;
import com.violet.backend.reservation.CustomerReservationService;
import com.violet.backend.reservation.ReservationAccessService;
import com.violet.backend.reservation.ReservationDtos;
import com.violet.backend.reservation.ReservationLinkService;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.repository.ProductOptionRepository;
import com.violet.backend.reservation.repository.ProductQuestionRepository;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ProductTopicRepository;
import com.violet.backend.reservation.repository.ReservationChangeRequestRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
import com.violet.backend.seller.repository.HolidayRepository;
import com.violet.backend.seller.repository.RecurringHolidayRepository;
import com.violet.backend.seller.repository.SellerRepository;
import com.violet.backend.seller.repository.WeeklyScheduleRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class CustomerReservationServiceCancellationTest {
    private static final String ORDER_CODE = "VLT-TEST-ORDER";
    private static final String ACCESS_TOKEN = "customer-access-token";
    private static final long RESERVATION_ID = 42L;
    private static final long PAYMENT_ID = 7L;

    private Reservation reservation;
    private PaymentService paymentService;
    private CustomerReservationService service;

    @BeforeEach
    void setUp() {
        ReservationAccessService access = mock(ReservationAccessService.class);
        ReservationRepository reservations = mock(ReservationRepository.class);
        ProductRepository products = mock(ProductRepository.class);
        ReservationChangeRequestRepository changes = mock(ReservationChangeRequestRepository.class);
        paymentService = mock(PaymentService.class);

        reservation = Reservation.create(
                1L, 2L, 3L, null, ORDER_CODE, "고객", "전화",
                "010-1111-2222", "01011112222", LocalDate.of(2026, 9, 20),
                LocalTime.of(14, 0), (short) 30, null, null,
                null, null, null, null, null);
        ReflectionTestUtils.setField(reservation, "reservationId", RESERVATION_ID);
        reservation.paymentCompleted();

        Payment payment = Payment.created(
                RESERVATION_ID, PaymentProvider.MOCK, "mock-session-42",
                "violet-mock", "상담 상품", 11_000);
        ReflectionTestUtils.setField(payment, "paymentId", PAYMENT_ID);
        payment.captured("MOCK_PAYMENT_CAPTURED", "완료");

        when(access.requireId(ORDER_CODE, ACCESS_TOKEN)).thenReturn(RESERVATION_ID);
        when(reservations.findByIdForUpdate(RESERVATION_ID)).thenReturn(Optional.of(reservation));
        when(paymentService.findPaymentForReservation(RESERVATION_ID)).thenReturn(payment);
        when(products.findById(3L)).thenReturn(Optional.empty());
        when(changes.findByReservationIdOrderByRequestedAtDesc(RESERVATION_ID)).thenReturn(List.of());

        service = new CustomerReservationService(
                mock(SellerRepository.class), mock(CustomerRepository.class), products,
                mock(ProductOptionRepository.class), mock(ProductQuestionRepository.class),
                mock(ProductTopicRepository.class), reservations, changes,
                mock(HolidayRepository.class), mock(WeeklyScheduleRepository.class),
                mock(RecurringHolidayRepository.class), mock(ReservationLinkService.class),
                access, mock(PaymentRepository.class), paymentService);
    }

    @Test
    void cancelsPendingPaidReservationOnlyAfterFullRefundCompletes() {
        when(paymentService.refundFull(PAYMENT_ID, "고객 취소: 일정 변경"))
                .thenReturn(refundResponse("완료"));

        PublicDtos.ReservationView response = service.cancel(
                ORDER_CODE, ACCESS_TOKEN, new ReservationDtos.CancelRequest("일정 변경"));

        assertThat(reservation.getStatus()).isEqualTo("고객취소");
        assertThat(reservation.getCancelReason()).isEqualTo("일정 변경");
        assertThat(response.status()).isEqualTo("고객취소");
        assertThat(response.cancelReason()).isEqualTo("일정 변경");
        verify(paymentService).refundFull(PAYMENT_ID, "고객 취소: 일정 변경");
    }

    @Test
    void keepsPendingReservationWhenFullRefundIsStillProcessing() {
        when(paymentService.refundFull(PAYMENT_ID, "고객 취소: 일정 변경"))
                .thenReturn(refundResponse("처리중"));

        assertThatThrownBy(() -> service.cancel(
                ORDER_CODE, ACCESS_TOKEN, new ReservationDtos.CancelRequest("일정 변경")))
                .isInstanceOf(BadRequestException.class)
                .hasMessage("자동 환불이 완료되지 않아 예약을 취소할 수 없습니다.");

        assertThat(reservation.getStatus()).isEqualTo("승인대기");
        assertThat(reservation.getCancelReason()).isNull();
        verify(paymentService).refundFull(PAYMENT_ID, "고객 취소: 일정 변경");
    }

    private PaymentDtos.RefundResponse refundResponse(String status) {
        return new PaymentDtos.RefundResponse(
                99L, PAYMENT_ID, status.equals("완료") ? "mock-refund-99" : null,
                11_000, 1_000, 0, 0, "고객 취소: 일정 변경", status,
                null, null, LocalDateTime.now(), status.equals("완료") ? LocalDateTime.now() : null);
    }
}
