package com.violet.backend.seller;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

public final class SellerManagementDtos {
    private SellerManagementDtos() {}

    public record MeResponse(Long sellerId, String phoneNumber, String displayName, String profileIntro,
                             String profileImageUrl, Short cancelDeadlineMin, String bookingNotice,
                             String cancelPolicy, String timezone, String kakaoChannelUrl,
                             String publicSlug, List<String> tags) {}

    public record ProfileRequest(@NotBlank @Size(max = 50) String displayName,
                                 @Size(max = 255) String profileIntro,
                                 @Size(max = 500) String profileImageUrl,
                                 @Size(max = 80) String publicSlug,
                                 List<String> tags) {}

    public record PolicyRequest(@Size(max = 10000) String bookingNotice,
                                @Size(max = 10000) String cancelPolicy,
                                @PositiveOrZero Short cancelDeadlineMin) {}

    public record ChannelRequest(@NotBlank String channelType,
                                 @NotBlank @Size(max = 500) String channelUrl,
                                 @Size(max = 100) String channelLabel,
                                 Short displayOrder,
                                 Boolean active,
                                 Boolean representative) {}

    public record NoticeRequest(@NotBlank @Size(max = 100) String title,
                                @NotBlank String content) {}

    public record OptionRequest(Long id,
                                @NotNull @Min(5) @Max(1440) Short durationMin,
                                @NotNull @Positive Integer unitPrice,
                                @Size(max = 500) String description,
                                Short displayOrder,
                                Boolean active) {}

    public record QuestionRequest(@NotBlank @Size(max = 500) String questionText,
                                  Boolean required,
                                  Short displayOrder,
                                  Boolean active) {}

    public record TopicRequest(@NotBlank @Size(max = 50) String topicCode,
                               @NotBlank @Size(max = 100) String label,
                               Short displayOrder,
                               Boolean active) {}

    public record ProductRequest(@NotBlank String productType,
                                 @NotBlank @Size(max = 100) String name,
                                 @NotNull @Positive Integer unitPrice,
                                 @Min(5) @Max(1440) Short durationMin,
                                 @Size(max = 500) String description,
                                 Short maxQuestionCount,
                                 Boolean active,
                                 List<OptionRequest> options,
                                 List<QuestionRequest> questions,
                                 Boolean subjectEnabled,
                                 Boolean currentSituationEnabled,
                                 List<TopicRequest> topics) {}

    public record ProductView(Long productId, String productType, String name, Short durationMin,
                              Integer unitPrice, String description, Short displayOrder,
                              Short maxQuestionCount, boolean active, boolean subjectEnabled,
                              boolean currentSituationEnabled, List<OptionView> options,
                              List<QuestionView> questions, List<TopicView> topics) {}

    public record OptionView(Long id, Short durationMin, Integer unitPrice, String description,
                             Short displayOrder, boolean active) {}

    public record QuestionView(Long id, String questionText, boolean required,
                               Short displayOrder, boolean active) {}

    public record TopicView(Long id, String topicCode, String label, Short displayOrder,
                            boolean active) {}

    public record ActivationRequest(@NotNull Boolean active) {}

    public record ScheduleRequest(@Min(1) @Max(7) short dayOfWeek,
                                  @NotNull LocalTime startTime,
                                  @NotNull LocalTime endTime,
                                  Boolean endNextDay) {
        public boolean endsNextDay() { return Boolean.TRUE.equals(endNextDay); }
    }

    public record HolidayRequest(@NotNull LocalDate holidayDate,
                                 @Size(max = 200) String reason,
                                 boolean recurring,
                                 Boolean active) {}

    public record RegularHolidayRequest(@Min(1) @Max(7) short dayOfWeek,
                                        @Size(max = 200) String reason,
                                        Boolean active) {}
}
