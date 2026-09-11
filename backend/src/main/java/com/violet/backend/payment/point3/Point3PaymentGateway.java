package com.violet.backend.payment.point3;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.violet.backend.config.Point3Properties;
import com.violet.backend.payment.gateway.PaymentGateway;
import com.violet.backend.payment.gateway.PaymentGatewayDtos;
import com.violet.backend.payment.gateway.PaymentGatewayException;
import com.violet.backend.payment.gateway.PaymentProvider;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.ResourceAccessException;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestClientResponseException;

@Component
public class Point3PaymentGateway implements PaymentGateway {
    private static final Logger log = LoggerFactory.getLogger(Point3PaymentGateway.class);

    private final RestClient client;
    private final Point3Properties properties;
    private final ObjectMapper objectMapper;

    public Point3PaymentGateway(RestClient.Builder builder, Point3Properties properties, ObjectMapper objectMapper) {
        SimpleClientHttpRequestFactory requestFactory = new SimpleClientHttpRequestFactory();
        requestFactory.setConnectTimeout(properties.normalizedConnectTimeout());
        requestFactory.setReadTimeout(properties.normalizedReadTimeout());
        this.client = builder.baseUrl(properties.normalizedApiUrl()).requestFactory(requestFactory).build();
        this.properties = properties;
        this.objectMapper = objectMapper;
    }

    @Override
    public PaymentProvider provider() {
        return PaymentProvider.POINT3;
    }

    @Override
    public void validateConfiguration() {
        try {
            properties.requiredClientId();
            properties.requiredAccessToken();
        } catch (IllegalStateException ex) {
            String code = ex.getMessage() != null && ex.getMessage().contains("CLIENT_ID")
                    ? "POINT3_CLIENT_ID_MISSING" : "POINT3_ACCESS_TOKEN_MISSING";
            throw new PaymentGatewayException(code, ex.getMessage(), ex);
        }
    }

    @Override
    public PaymentGatewayDtos.Session createSession(Integer amount, String productName) {
        PaymentGatewayDtos.Session session = execute(() -> client.post()
                .uri("/payment/v3/session")
                .contentType(MediaType.APPLICATION_JSON)
                .headers(headers -> headers.setBearerAuth(properties.requiredAccessToken()))
                .body(new CreateSessionRequest(amount, productName))
                .retrieve()
                .body(PaymentGatewayDtos.Session.class));
        if (session == null || session.id() == null || !"created".equals(session.status())
                || session.createdAt() == null || session.createdAt().isBlank()
                || session.updatedAt() == null || session.updatedAt().isBlank()) {
            throw uncertainResponse("POINT3_INVALID_SESSION_RESPONSE", "P3 결제 세션 생성 응답이 올바르지 않습니다.");
        }
        validateSessionClientId(session);
        return session;
    }

    @Override
    public PaymentGatewayDtos.Session getSession(String sessionId) {
        PaymentGatewayDtos.Session session = execute(() -> client.get()
                .uri("/payment/v3/session/{sessionId}", sessionId)
                .headers(headers -> headers.setBearerAuth(properties.requiredAccessToken()))
                .retrieve()
                .body(PaymentGatewayDtos.Session.class));
        if (session == null || session.id() == null || session.id().isBlank() || session.status() == null
                || session.createdAt() == null || session.createdAt().isBlank()
                || session.updatedAt() == null || session.updatedAt().isBlank()) {
            throw uncertainResponse("POINT3_INVALID_SESSION_RESPONSE", "P3 결제 세션 조회 응답이 올바르지 않습니다.");
        }
        if (!sessionId.equals(session.id())) {
            throw uncertainResponse("POINT3_SESSION_MISMATCH", "P3 결제 세션 조회 응답의 식별값이 일치하지 않습니다.");
        }
        validateSessionClientId(session);
        return session;
    }

    @Override
    public PaymentGatewayDtos.Capture capture(String sessionId) {
        String maskedSessionId = maskSessionId(sessionId);
        log.info("P3 capture request started: sessionId={}", maskedSessionId);
        PaymentGatewayDtos.Capture capture = execute(() -> client.post()
                .uri("/capture/v2/{sessionId}", sessionId)
                .headers(headers -> headers.setBearerAuth(properties.requiredAccessToken()))
                .retrieve()
                .body(PaymentGatewayDtos.Capture.class));
        log.info("P3 capture response received: sessionId={}, status={}", maskedSessionId,
                capture == null ? null : capture.status());
        if (capture == null || capture.id() == null || capture.id().isBlank()
                || capture.status() == null
                || !java.util.Set.of("captured", "expired", "failed", "processing").contains(capture.status())
                || capture.outcome() == null || capture.outcome().type() == null || capture.outcome().type().isBlank()
                || capture.outcome().code() == null || capture.outcome().code().isBlank()
                || capture.outcome().message() == null || capture.outcome().message().isBlank()
                || capture.committedAt() == null || capture.committedAt().isBlank()) {
            throw uncertainResponse("POINT3_INVALID_CAPTURE_RESPONSE", "P3 결제 승인 응답이 올바르지 않습니다.");
        }
        if (!sessionId.equals(capture.id())) {
            throw uncertainResponse("POINT3_SESSION_MISMATCH", "P3 결제 승인 응답의 식별값이 일치하지 않습니다.");
        }
        return capture;
    }

    @Override
    public PaymentGatewayDtos.Refund createRefund(String sessionId, String idempotencyKey, Integer amount,
                                                  Integer taxFreeAmount, Integer vat, String reason) {
        String maskedSessionId = maskSessionId(sessionId);
        log.info("P3 refund request started: sessionId={}", maskedSessionId);
        PaymentGatewayDtos.Refund refund = execute(() -> client.post()
                .uri("/refunds/v1/{sessionId}", sessionId)
                .contentType(MediaType.APPLICATION_JSON)
                .headers(headers -> {
                    headers.setBearerAuth(properties.requiredAccessToken());
                    headers.set("Idempotency-Key", idempotencyKey);
                })
                .body(new CreateRefundRequest(amount, taxFreeAmount, vat, reason))
                .retrieve()
                .body(PaymentGatewayDtos.Refund.class));
        log.info("P3 refund response received: sessionId={}, status={}", maskedSessionId,
                refund == null ? null : refund.status());
        if (refund == null || refund.id() == null || refund.id().isBlank()
                || refund.paymentSessionId() == null || !"completed".equals(refund.status())
                || refund.clientId() == null || refund.clientId().isBlank()
                || refund.amount() == null || refund.amount() <= 0
                || !"KRW".equals(refund.currency())
                || refund.taxFreeAmount() == null || refund.taxFreeAmount() < 0
                || refund.vat() == null || refund.vat() < 0
                || (long) refund.taxFreeAmount() + refund.vat() > refund.amount()
                || refund.fee() == null || refund.reason() == null || refund.reason().isBlank()
                || refund.createdAt() == null || refund.createdAt().isBlank()
                || refund.updatedAt() == null || refund.updatedAt().isBlank()) {
            throw uncertainResponse("POINT3_INVALID_REFUND_RESPONSE", "P3 결제 취소 응답이 올바르지 않습니다.");
        }
        if (!sessionId.equals(refund.paymentSessionId())) {
            throw uncertainResponse("POINT3_SESSION_MISMATCH", "P3 결제 취소 응답의 세션 식별값이 일치하지 않습니다.");
        }
        validateClientId(refund.clientId(), "P3 결제 취소 응답의 clientId가 설정값과 일치하지 않습니다.");
        return refund;
    }

    @Override
    public PaymentGatewayDtos.RefundStatus getRefundStatus(String sessionId) {
        String maskedSessionId = maskSessionId(sessionId);
        log.info("P3 refund status request started: sessionId={}", maskedSessionId);
        PaymentGatewayDtos.RefundStatus status = execute(() -> client.get()
                .uri("/refunds/v1/{sessionId}", sessionId)
                .headers(headers -> headers.setBearerAuth(properties.requiredAccessToken()))
                .retrieve()
                .body(PaymentGatewayDtos.RefundStatus.class));
        log.info("P3 refund status response received: sessionId={}, status={}", maskedSessionId,
                status == null ? null : status.status());
        validateRefundSession(sessionId, status);
        return status;
    }

    @Override
    public PaymentGatewayDtos.RefundStatus resumeRefund(String sessionId) {
        String maskedSessionId = maskSessionId(sessionId);
        log.info("P3 refund resume request started: sessionId={}", maskedSessionId);
        PaymentGatewayDtos.RefundStatus status = execute(() -> client.post()
                .uri("/refunds/v1/{sessionId}/resume", sessionId)
                .headers(headers -> headers.setBearerAuth(properties.requiredAccessToken()))
                .retrieve()
                .body(PaymentGatewayDtos.RefundStatus.class));
        log.info("P3 refund resume response received: sessionId={}, status={}", maskedSessionId,
                status == null ? null : status.status());
        validateRefundSession(sessionId, status);
        return status;
    }

    private <T> T execute(java.util.function.Supplier<T> request) {
        try {
            return request.get();
        } catch (RestClientResponseException ex) {
            throw apiException(ex);
        } catch (ResourceAccessException ex) {
            throw new PaymentGatewayException("POINT3_NETWORK_ERROR", "P3 API 응답을 확인하지 못했습니다.", ex);
        } catch (RestClientException ex) {
            throw new PaymentGatewayException("POINT3_RESPONSE_ERROR", "P3 API 응답을 처리하지 못했습니다.", ex);
        }
    }

    private PaymentGatewayException apiException(RestClientResponseException ex) {
        String code = "POINT3_HTTP_" + ex.getStatusCode().value();
        String message = "P3 API 요청에 실패했습니다.";
        try {
            JsonNode root = objectMapper.readTree(ex.getResponseBodyAsString());
            JsonNode detail = root.has("result") ? root.path("result") : root.path("error");
            if (detail.hasNonNull("code")) code = detail.get("code").asText();
            if (detail.hasNonNull("message")) message = detail.get("message").asText();
            else if (root.hasNonNull("message")) message = root.get("message").asText();
        } catch (Exception ignored) {
            // 오류 응답 형식이 달라도 토큰이나 원문을 외부 응답에 노출하지 않습니다.
        }
        return new PaymentGatewayException(ex.getStatusCode().value(), code, message);
    }

    private void validateRefundSession(String sessionId, PaymentGatewayDtos.RefundStatus status) {
        if (status == null || status.paymentSessionId() == null
                || status.clientId() == null || status.clientId().isBlank() || status.status() == null
                || !java.util.Set.of("refundable", "processing", "partiallyRefunded", "fullyRefunded").contains(status.status())
                || status.originalAmount() == null || status.currency() == null
                || status.originalAmount() <= 0 || !"KRW".equals(status.currency())
                || status.refundableAmount() == null || status.refundableAmount() < 0
                || status.refundableAmount() > status.originalAmount()
                || status.canCreateRefund() == null || status.refunds() == null) {
            throw uncertainResponse("POINT3_INVALID_REFUND_STATUS", "P3 결제 취소 상태 응답이 올바르지 않습니다.");
        }
        if (!sessionId.equals(status.paymentSessionId())) {
            throw uncertainResponse("POINT3_SESSION_MISMATCH", "P3 결제 취소 상태의 세션 식별값이 일치하지 않습니다.");
        }
        validateClientId(status.clientId(), "P3 결제 취소 상태의 clientId가 설정값과 일치하지 않습니다.");
    }

    private PaymentGatewayException uncertainResponse(String code, String message) {
        return new PaymentGatewayException(code, message, new IllegalStateException(message));
    }

    private void validateSessionClientId(PaymentGatewayDtos.Session session) {
        if (session.clientId() == null || session.clientId().isBlank()) {
            throw uncertainResponse("POINT3_INVALID_SESSION_RESPONSE", "P3 결제 세션 응답에 clientId가 없습니다.");
        }
        validateClientId(session.clientId(), "P3 결제 세션 응답의 clientId가 설정값과 일치하지 않습니다.");
    }

    private void validateClientId(String responseClientId, String message) {
        if (!properties.requiredClientId().equals(responseClientId)) {
            throw new PaymentGatewayException(400, "POINT3_CLIENT_MISMATCH", message);
        }
    }

    private String maskSessionId(String sessionId) {
        if (sessionId == null || sessionId.isBlank()) return "***";
        if (sessionId.length() <= 16) return sessionId.substring(0, Math.min(4, sessionId.length())) + "...";
        return sessionId.substring(0, 10) + "..." + sessionId.substring(sessionId.length() - 6);
    }

    @JsonInclude(JsonInclude.Include.NON_NULL)
    private record CreateSessionRequest(Integer amount, String productName) {}

    private record CreateRefundRequest(Integer refundAmount, Integer refundTaxFreeAmount,
                                       Integer refundVat, String reason) {}
}
