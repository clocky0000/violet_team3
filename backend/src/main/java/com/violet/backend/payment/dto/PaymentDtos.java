package com.violet.backend.payment.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;

import java.time.LocalDateTime;
import java.util.List;

public final class PaymentDtos {
    private PaymentDtos() {}

    public record CreateSessionRequest(@NotNull Long reservationId) {}

    public record CaptureRequest(@NotBlank String sessionId, String payerId) {}

    public record RefundRequest(
            @Positive Integer amount,
            @PositiveOrZero Integer vat,
            @PositiveOrZero Integer taxFreeAmount,
            @NotBlank @Size(max = 200) String reason
    ) {}

    public record PaymentResponse(
            Long paymentId,
            Long reservationId,
            String paymentMode,
            boolean clientCheckoutRequired,
            String sessionId,
            String clientId,
            String payerId,
            String productName,
            Integer amount,
            Integer supplyAmount,
            Integer vat,
            Integer taxFreeAmount,
            String taxationType,
            String tradeOpt,
            String status,
            String outcomeCode,
            String outcomeMessage,
            LocalDateTime capturedAt
    ) {}

    public record RefundResponse(
            Long refundId,
            Long paymentId,
            String providerRefundId,
            Integer amount,
            Integer vat,
            Integer taxFreeAmount,
            Integer fee,
            String reason,
            String status,
            String failureCode,
            String failureMessage,
            LocalDateTime requestedAt,
            LocalDateTime completedAt
    ) {}

    public record RefundSummaryResponse(
            Long paymentId,
            Integer originalAmount,
            Integer refundedAmount,
            Integer refundableAmount,
            String status
    ) {}

    public record FortuneDrawRequest(
            @NotNull @Min(1) @Max(3) Integer selectedPosition
    ) {}

    public record FortuneResponse(
            Long paymentId,
            Integer selectedPosition,
            String cardCode,
            String cardNameKo,
            String cardNameEn,
            String message,
            List<String> keywords,
            LocalDateTime drawnAt
    ) {}
}
