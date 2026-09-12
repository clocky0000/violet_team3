package com.violet.backend.reservation;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;

public final class SellerInboxDtos {
    private SellerInboxDtos() {}

    public record ApplicationItem(
            Long reservationId,
            String status,
            String statusLabel,
            String productType,
            String productName,
            LocalDate reservedDate,
            LocalTime reservedTime,
            Short durationMin,
            Short questionCount,
            String contactMethod,
            LocalDateTime requestedAt
    ) {}

    public record ApplicationPage(
            List<ApplicationItem> items,
            int page,
            int size,
            long totalElements,
            int totalPages
    ) {}

    public record RequestSummary(long pendingReservationCount, long pendingCancellationCount) {}
}
