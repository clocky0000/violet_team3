package com.violet.backend.reservation;

import com.fasterxml.jackson.databind.JsonNode;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

public final class SellerCancellationDtos {
    private SellerCancellationDtos() {
    }

    public record RequestView(
            Long changeRequestId,
            Long reservationId,
            String requestType,
            String status,
            String reservationStatus,
            String customerName,
            LocalDateTime requestedAt,
            LocalDateTime receivedAt,
            String reason,
            LocalDate reservedDate,
            LocalTime reservedTime,
            String productType,
            String productName,
            Short durationMin,
            Short questionCount,
            String contactMethod,
            String contactValue,
            String notifyPhone,
            Long paymentId,
            Integer paymentAmount,
            JsonNode questionContents,
            JsonNode preQuestionAnswers,
            String responseReason,
            LocalDateTime respondedAt
    ) {
    }

    public record DecisionResponse(
            RequestView cancellationRequest,
            com.violet.backend.publicapi.PublicDtos.ReservationView reservation,
            com.violet.backend.payment.dto.PaymentDtos.RefundResponse refund
    ) {
    }
}
