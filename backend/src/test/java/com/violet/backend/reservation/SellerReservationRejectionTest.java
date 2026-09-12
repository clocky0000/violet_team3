package com.violet.backend.reservation;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.notification.NotificationService;
import com.violet.backend.notification.repository.NotificationRepository;
import com.violet.backend.payment.repository.PaymentRepository;
import com.violet.backend.payment.service.PaymentService;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ReservationChangeRequestRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
import com.violet.backend.seller.repository.HolidayRepository;
import com.violet.backend.seller.repository.WeeklyScheduleRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class SellerReservationRejectionTest {
    private Reservation reservation;
    private NotificationService notifications;
    private SellerReservationService service;

    @BeforeEach
    void setUp() {
        ReservationRepository reservations = mock(ReservationRepository.class);
        reservation = mock(Reservation.class);
        notifications = mock(NotificationService.class);
        PaymentService payments = mock(PaymentService.class);

        when(reservations.findByIdForUpdate(100L)).thenReturn(Optional.of(reservation));
        when(reservation.getSellerId()).thenReturn(1L);
        when(reservation.getStatus()).thenReturn("승인대기");
        when(payments.findPaymentForReservation(100L)).thenReturn(null);

        service = new SellerReservationService(
                reservations, mock(ReservationChangeRequestRepository.class), mock(ProductRepository.class),
                mock(WeeklyScheduleRepository.class), mock(HolidayRepository.class),
                mock(PaymentRepository.class), mock(CustomerReservationService.class), payments,
                notifications, mock(NotificationRepository.class), false);
    }

    @Test
    void requiresMessageForOtherReason() {
        assertThatThrownBy(() -> service.reject(1L, 100L,
                new ReservationDtos.SellerRejectRequest("OTHER", null, null)))
                .isInstanceOf(BadRequestException.class)
                .hasMessage("기타 사유를 선택하면 고객에게 전달할 메시지를 입력해야 합니다.");
    }

    @Test
    void storesStructuredReasonAndSendsCustomerMessage() {
        service.reject(1L, 100L,
                new ReservationDtos.SellerRejectRequest(
                        "TIME_UNAVAILABLE", "21시 이후에는 상담 가능합니다.", null));

        verify(reservation).reject("TIME_UNAVAILABLE", "21시 이후에는 상담 가능합니다.",
                "해당 시간에 상담이 어려워요 - 21시 이후에는 상담 가능합니다.");
        verify(notifications).rejected(reservation,
                "해당 시간에 상담이 어려워요 - 21시 이후에는 상담 가능합니다.");
    }
}
