package com.violet.backend.reservation;

import com.violet.backend.payment.dto.PaymentDtos;

public record ReservationRejectResponse(
        Long reservationId,
        String reservationStatus,
        String rejectionReason,
        PaymentDtos.RefundResponse refund
) {
}
