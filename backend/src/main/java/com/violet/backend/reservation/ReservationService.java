package com.violet.backend.reservation;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.common.NotFoundException;
import com.violet.backend.payment.domain.Payment;
import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.service.PaymentService;
import com.violet.backend.notification.NotificationService;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.repository.ReservationRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ReservationService {
    private final ReservationRepository reservationRepository;
    private final PaymentService paymentService;
    private final NotificationService notifications;

    public ReservationService(ReservationRepository reservationRepository, PaymentService paymentService, NotificationService notifications) {
        this.reservationRepository = reservationRepository;
        this.paymentService = paymentService;
        this.notifications = notifications;
    }

    @Transactional
    public ReservationRejectResponse reject(Long reservationId, Long sellerId, RejectReservationRequest request) {
        Reservation reservation = reservationRepository.findByIdForUpdate(reservationId)
                .orElseThrow(() -> new NotFoundException("예약을 찾을 수 없습니다: " + reservationId));
        if (!reservation.getSellerId().equals(sellerId)) {
            throw new BadRequestException("해당 예약의 셀러만 거절할 수 있습니다.");
        }
        if (!"승인대기".equals(reservation.getStatus())) {
            throw new BadRequestException("승인대기 상태의 예약만 거절할 수 있습니다.");
        }

        String reason = request.reason() == null || request.reason().isBlank()
                ? "셀러가 예약을 거절했습니다." : request.reason();
        Payment payment = paymentService.findPaymentForReservation(reservationId);
        PaymentDtos.RefundResponse refund = null;
        if (payment != null && "처리중".equals(payment.getStatus())) {
            throw new BadRequestException("결제 결과를 확인한 후 예약을 거절할 수 있습니다.");
        }
        if (payment != null && "결제완료".equals(payment.getStatus())) {
            refund = paymentService.refundFull(payment.getPaymentId(), "셀러 예약 거절: " + reason);
            if (!"완료".equals(refund.status())) throw new BadRequestException("자동 환불에 실패하여 예약을 거절하지 못했습니다.");
        }
        reservation.reject(reason);
        reservationRepository.save(reservation);
        if (refund != null) {
            notifications.rejectedWithRefund(reservation, refund.amount(), reason);
        } else {
            notifications.rejected(reservation);
        }
        return new ReservationRejectResponse(reservation.getReservationId(), reservation.getStatus(), reason, refund);
    }
}
