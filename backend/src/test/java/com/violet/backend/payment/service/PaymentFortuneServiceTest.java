package com.violet.backend.payment.service;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.payment.domain.Payment;
import com.violet.backend.payment.domain.PaymentFortune;
import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.gateway.PaymentProvider;
import com.violet.backend.payment.repository.PaymentFortuneRepository;
import com.violet.backend.payment.repository.PaymentRepository;
import com.violet.backend.reservation.ReservationAccessService;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import java.util.Optional;
import java.util.concurrent.atomic.AtomicReference;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class PaymentFortuneServiceTest {
    @Test
    void drawsOnceForCompletedPaymentAndReturnsSameResultOnRetry() {
        PaymentRepository payments = mock(PaymentRepository.class);
        PaymentFortuneRepository fortunes = mock(PaymentFortuneRepository.class);
        ReservationAccessService reservationAccess = mock(ReservationAccessService.class);
        Payment payment = payment("결제완료");
        AtomicReference<PaymentFortune> stored = new AtomicReference<>();

        when(payments.findReservationIdByPaymentId(7L)).thenReturn(Optional.of(42L));
        when(payments.findByIdForUpdate(7L)).thenReturn(Optional.of(payment));
        when(fortunes.findByPaymentId(7L)).thenAnswer(invocation -> Optional.ofNullable(stored.get()));
        when(fortunes.save(any(PaymentFortune.class))).thenAnswer(invocation -> {
            PaymentFortune fortune = invocation.getArgument(0);
            stored.set(fortune);
            return fortune;
        });

        PaymentFortuneService service = new PaymentFortuneService(payments, fortunes, reservationAccess);
        PaymentDtos.FortuneResponse first = service.draw(
                7L, "reservation-token", new PaymentDtos.FortuneDrawRequest(1));
        PaymentDtos.FortuneResponse retry = service.draw(
                7L, "reservation-token", new PaymentDtos.FortuneDrawRequest(3));

        assertThat(first.cardCode()).isIn("WHEEL_OF_FORTUNE", "THE_STAR", "THE_SUN");
        assertThat(first.selectedPosition()).isEqualTo(1);
        assertThat(retry).isEqualTo(first);
        verify(fortunes).save(any(PaymentFortune.class));
        verify(reservationAccess, org.mockito.Mockito.times(2)).verify(42L, "reservation-token");
    }

    @Test
    void rejectsDrawBeforePaymentIsCompleted() {
        PaymentRepository payments = mock(PaymentRepository.class);
        PaymentFortuneRepository fortunes = mock(PaymentFortuneRepository.class);
        ReservationAccessService reservationAccess = mock(ReservationAccessService.class);

        when(payments.findReservationIdByPaymentId(7L)).thenReturn(Optional.of(42L));
        when(payments.findByIdForUpdate(7L)).thenReturn(Optional.of(payment("생성")));
        when(fortunes.findByPaymentId(7L)).thenReturn(Optional.empty());

        PaymentFortuneService service = new PaymentFortuneService(payments, fortunes, reservationAccess);

        assertThatThrownBy(() -> service.draw(
                7L, "reservation-token", new PaymentDtos.FortuneDrawRequest(2)))
                .isInstanceOf(BadRequestException.class)
                .hasMessage("결제가 완료된 뒤에만 오늘의 카드를 뽑을 수 있습니다.");
        verify(fortunes, never()).save(any());
    }

    private Payment payment(String status) {
        Payment payment = Payment.created(42L, PaymentProvider.MOCK, "mock-session-42",
                "violet-mock", "상담 상품", 11_000);
        ReflectionTestUtils.setField(payment, "paymentId", 7L);
        if ("결제완료".equals(status)) payment.captured("MOCK_PAYMENT_CAPTURED", "완료");
        return payment;
    }
}
