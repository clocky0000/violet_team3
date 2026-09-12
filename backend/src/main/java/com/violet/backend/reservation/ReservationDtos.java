package com.violet.backend.reservation;

import com.fasterxml.jackson.databind.JsonNode;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;
import java.time.LocalTime;

public final class ReservationDtos {
    private ReservationDtos() {}

    public record CreateRequest(@NotNull Long productId, Long productOptionId,
                                @NotBlank @Size(max = 50) String customerName,
                                @NotBlank String contactMethod,
                                @NotBlank @Size(max = 200) String contactValue,
                                @NotBlank String notifyPhone,
                                @NotNull LocalDate reservedDate, LocalTime reservedTime,
                                @Positive Short durationMin, @Positive Short questionCount,
                                JsonNode questionContents, String topicCode,
                                @Size(max = 100) String topicOther, String currentSituation,
                                JsonNode preQuestionAnswers, String customerMemo,
                                @AssertTrue boolean agreedTerms,
                                @AssertTrue boolean agreedPrivacy) {}

    public record UpdateRequest(@NotNull Long productId, Long productOptionId,
                                @NotBlank @Size(max = 50) String customerName,
                                @NotBlank String contactMethod,
                                @NotBlank @Size(max = 200) String contactValue,
                                @NotBlank String notifyPhone,
                                @NotNull LocalDate reservedDate, LocalTime reservedTime,
                                @Positive Short durationMin, @Positive Short questionCount,
                                JsonNode questionContents, String topicCode,
                                @Size(max = 100) String topicOther, String currentSituation,
                                JsonNode preQuestionAnswers, String customerMemo,
                                @AssertTrue boolean agreedTerms,
                                @AssertTrue boolean agreedPrivacy) {}

    public record ScheduleChangeRequest(@NotNull LocalDate reservedDate, LocalTime reservedTime) {}
    public record CancelRequest(@Size(max = 500) String reason) {}
    public record ChangeRequest(@NotBlank String type, LocalDate requestedDate,
                                LocalTime requestedTime, @Size(max = 500) String reason) {}
    public record SellerDecision(@Size(max = 500) String reason) {}

    public record SellerRejectRequest(@Size(max = 40) String reasonCode,
                                      @Size(max = 500) String message,
                                      @Size(max = 500) String reason) {}

    public record RequestDecision(@NotBlank String decision, @Size(max = 500) String reason) {}
    public record TimetableQuery(LocalDate from, LocalDate to, String status) {}
}
