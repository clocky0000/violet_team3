package com.violet.backend.publicapi;

import com.fasterxml.jackson.databind.JsonNode;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;

public final class PublicDtos {
    private PublicDtos() {}

    public record SellerPage(Long sellerId, String publicSlug, String displayName, String profileIntro,
                             String profileImageUrl, String bookingNotice, String cancelPolicy,
                             String kakaoChannelUrl, List<String> tags, List<Channel> channels,
                             List<Notice> notices, List<Product> products) {}

    public record Channel(String type, String label, String url, boolean representative) {}
    public record Notice(Long id, String type, String title, String content) {}

    public record Product(Long id, String type, String name, Integer unitPrice, Short durationMin,
                          String description, Short maxQuestionCount, boolean subjectEnabled,
                          boolean currentSituationEnabled, List<TimeOption> options,
                          List<Question> questions, List<Topic> topics) {}

    public record TimeOption(Long id, Short durationMin, Integer unitPrice, String description) {}
    public record Question(Long id, String text, boolean required, Short displayOrder) {}
    public record Topic(Long id, String code, String label, Short displayOrder) {}

    public record Slot(LocalDate date, LocalTime time, LocalDate endDate, LocalTime endTime,
                       LocalDateTime startsAt, LocalDateTime endsAt, Short durationMin,
                       boolean available, String reason) {}

    public record AvailableDate(LocalDate date, boolean available, String reason) {}

    public record CreateReservationResponse(Long reservationId, String orderCode, String accessToken,
                                            String publicUrl, String status, Integer estimatedAmount,
                                            LocalDateTime paymentExpiresAt, LocalDateTime accessTokenExpiresAt) {}

    public record ReservationView(Long reservationId, String orderCode, String status, String statusLabel,
                                  String customerName, String productType, String productName,
                                  LocalDate date, LocalTime time, Short durationMin, Short questionCount,
                                  JsonNode questions, JsonNode preQuestionAnswers, String topicCode,
                                  String topicOther, String currentSituation, String customerMemo,
                                  String contactMethod, String contactValue, String notifyPhone,
                                  String rejectedReason, String rejectionReasonCode, String rejectionMessage,
                                  LocalDateTime rejectedAt, String cancelReason, LocalDateTime requestedAt,
                                  LocalDateTime approvedAt, Integer estimatedAmount,
                                  LocalDateTime paymentExpiresAt, LocalDateTime accessTokenExpiresAt,
                                  List<ChangeRequest> changeRequests) {}

    public record ChangeRequest(Long id, String type, String status, LocalDate date, LocalTime time,
                                String reason, String responseReason, LocalDateTime requestedAt) {}
}
