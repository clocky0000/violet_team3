package com.violet.backend.payment.point3;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.violet.backend.config.Point3Properties;
import com.violet.backend.payment.gateway.PaymentGatewayDtos;
import com.violet.backend.payment.gateway.PaymentGatewayException;
import com.violet.backend.payment.gateway.PaymentProvider;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.client.ClientHttpRequestFactory;
import org.springframework.mock.http.client.MockClientHttpRequest;
import org.springframework.mock.http.client.MockClientHttpResponse;
import org.springframework.web.client.RestClient;

import java.io.IOException;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.Queue;
import java.util.concurrent.ConcurrentLinkedQueue;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.TimeUnit;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class Point3PaymentGatewayTest {
    private static final String ACCESS_TOKEN = "point3-test-token";

    private final ObjectMapper objectMapper = new ObjectMapper();
    private StubRequestFactory requestFactory;
    private Point3PaymentGateway gateway;

    @BeforeEach
    void setUp() {
        requestFactory = new StubRequestFactory();
        RestClient testClient = RestClient.builder()
                .baseUrl("https://api.point3.io")
                .requestFactory(requestFactory)
                .build();
        RestClient.Builder suppliedBuilder = mock(RestClient.Builder.class);
        when(suppliedBuilder.baseUrl(any(String.class))).thenReturn(suppliedBuilder);
        when(suppliedBuilder.requestFactory(any(ClientHttpRequestFactory.class))).thenReturn(suppliedBuilder);
        when(suppliedBuilder.build()).thenReturn(testClient);
        Point3Properties properties = new Point3Properties(
                "https://api.point3.io", "client-123", ACCESS_TOKEN,
                Duration.ofSeconds(1), Duration.ofSeconds(1));
        gateway = new Point3PaymentGateway(suppliedBuilder, properties, objectMapper);
    }

    @Test
    void createsPaymentSessionUsingOfficialRequestContract() throws Exception {
        requestFactory.enqueue(200, """
                {
                  "id":"ps_123","status":"created","clientId":"client-123",
                  "amount":33000,"currency":"KRW","supplyAmount":30000,
                  "taxFreeAmount":0,"vat":3000,"taxationType":"TAXABLE",
                  "productName":"30분 상담","displayMerchantName":"바이올렛",
                  "tradeOpt":"GENERAL","createdAt":"2026-09-10T00:00:00Z",
                  "updatedAt":"2026-09-10T00:00:00Z"
                }
                """);

        PaymentGatewayDtos.Session session = gateway.createSession(33_000, "30분 상담");

        assertThat(gateway.provider()).isEqualTo(PaymentProvider.POINT3);
        assertThat(session.id()).isEqualTo("ps_123");
        assertThat(session.status()).isEqualTo("created");
        assertThat(session.clientId()).isEqualTo("client-123");
        assertThat(session.amount()).isEqualTo(33_000);
        assertThat(session.vat()).isEqualTo(3_000);

        MockClientHttpRequest request = requestFactory.takeRequest();
        assertCommonRequest(request, "POST", "/payment/v3/session");
        assertThat(request.getHeaders().getFirst("Content-Type")).startsWith("application/json");
        assertThat(objectMapper.readTree(request.getBodyAsString())).isEqualTo(objectMapper.readTree("""
                {"amount":33000,"productName":"30분 상담"}
                """));
    }

    @Test
    void getsSessionAndMapsOptionalPayerId() throws Exception {
        requestFactory.enqueue(200, """
                {
                  "id":"ps_123","status":"identified","clientId":"client-123",
                  "amount":33000,"currency":"KRW","supplyAmount":30000,
                  "taxFreeAmount":0,"vat":3000,"productName":"30분 상담",
                  "tradeOpt":"GENERAL","payerId":"payer_123",
                  "createdAt":"2026-09-10T00:00:00Z","updatedAt":"2026-09-10T00:00:01Z"
                }
                """);

        PaymentGatewayDtos.Session session = gateway.getSession("ps_123");

        assertThat(session.id()).isEqualTo("ps_123");
        assertThat(session.status()).isEqualTo("identified");
        assertThat(session.payerId()).isEqualTo("payer_123");
        assertCommonRequest(requestFactory.takeRequest(), "GET", "/payment/v3/session/ps_123");
    }

    @Test
    void rejectsSessionWhoseClientIdDoesNotMatchConfiguredClientId() {
        requestFactory.enqueue(200, """
                {
                  "id":"ps_123","status":"created","clientId":"client-other",
                  "amount":33000,"currency":"KRW","supplyAmount":30000,
                  "taxFreeAmount":0,"vat":3000,"productName":"30분 상담",
                  "tradeOpt":"GENERAL","createdAt":"2026-09-10T00:00:00Z",
                  "updatedAt":"2026-09-10T00:00:01Z"
                }
                """);

        assertThatThrownBy(() -> gateway.createSession(33_000, "30분 상담"))
                .isInstanceOfSatisfying(PaymentGatewayException.class, exception -> {
                    assertThat(exception.code()).isEqualTo("POINT3_CLIENT_MISMATCH");
                    assertThat(exception.uncertain()).isFalse();
                });
    }

    @Test
    void capturesWithoutRequestBodyAndMapsAcceptedProcessingResponse() throws Exception {
        requestFactory.enqueue(202, """
                {
                  "id":"ps_123","object":"paymentCapture","status":"processing",
                  "outcome":{"type":"processing","code":"PAYMENT_CAPTURE_PROCESSING",
                  "message":"승인 처리 중"},"committedAt":"2026-09-10T00:00:00Z"
                }
                """);

        PaymentGatewayDtos.Capture capture = gateway.capture("ps_123");

        assertThat(capture.status()).isEqualTo("processing");
        assertThat(capture.outcome().type()).isEqualTo("processing");
        assertThat(capture.outcome().code()).isEqualTo("PAYMENT_CAPTURE_PROCESSING");
        MockClientHttpRequest request = requestFactory.takeRequest();
        assertCommonRequest(request, "POST", "/capture/v2/ps_123");
        assertThat(request.getBodyAsBytes()).isEmpty();
    }

    @Test
    void rejectsMalformedCaptureSuccessResponse() {
        requestFactory.enqueue(200, """
                {"id":"ps_123","status":"captured","committedAt":"2026-09-10"}
                """);

        assertThatThrownBy(() -> gateway.capture("ps_123"))
                .isInstanceOfSatisfying(PaymentGatewayException.class, exception ->
                        assertThat(exception.code()).isEqualTo("POINT3_INVALID_CAPTURE_RESPONSE"));
    }

    @Test
    void createsRefundWithIdempotencyHeaderAndOfficialJsonFieldNames() throws Exception {
        requestFactory.enqueue(200, """
                {
                   "id":"rf_123","paymentSessionId":"ps_123","clientId":"client-123",
                  "productName":"30분 상담","status":"completed","amount":11000,
                  "currency":"KRW","taxFreeAmount":0,"vat":1000,"fee":0,
                  "reason":"고객 취소","createdAt":"2026-09-10T00:00:00Z",
                  "updatedAt":"2026-09-10T00:00:01Z"
                }
                """);

        PaymentGatewayDtos.Refund refund = gateway.createRefund(
                "ps_123", "refund-key-123", 11_000, 0, 1_000, "고객 취소");

        assertThat(refund.id()).isEqualTo("rf_123");
        assertThat(refund.paymentSessionId()).isEqualTo("ps_123");
        assertThat(refund.status()).isEqualTo("completed");
        MockClientHttpRequest request = requestFactory.takeRequest();
        assertCommonRequest(request, "POST", "/refunds/v1/ps_123");
        assertThat(request.getHeaders().getFirst("Idempotency-Key")).isEqualTo("refund-key-123");
        assertThat(request.getHeaders().getFirst("Content-Type")).startsWith("application/json");
        assertThat(objectMapper.readTree(request.getBodyAsString())).isEqualTo(objectMapper.readTree("""
                {"refundAmount":11000,"refundTaxFreeAmount":0,"refundVat":1000,"reason":"고객 취소"}
                """));
    }

    @Test
    void getsAndResumesRefundStatusUsingOfficialPaths() throws Exception {
        String response = """
                {
                   "paymentSessionId":"ps_123","clientId":"client-123",
                  "status":"processing","originalAmount":33000,"currency":"KRW",
                  "refundableAmount":22000,"productName":"30분 상담","canCreateRefund":false,
                  "refunds":[{"id":"rf_123","status":"processing","amount":11000,
                  "currency":"KRW","taxFreeAmount":0,"vat":1000,"fee":0,
                  "reason":"고객 취소","failure":null,
                  "createdAt":"2026-09-10T00:00:00Z","updatedAt":"2026-09-10T00:00:01Z"}]
                }
                """;
        requestFactory.enqueue(200, response);
        requestFactory.enqueue(200, response);

        PaymentGatewayDtos.RefundStatus found = gateway.getRefundStatus("ps_123");
        PaymentGatewayDtos.RefundStatus resumed = gateway.resumeRefund("ps_123");

        assertThat(found.status()).isEqualTo("processing");
        assertThat(found.refundableAmount()).isEqualTo(22_000);
        assertThat(found.safeRefunds()).singleElement()
                .extracting(PaymentGatewayDtos.RefundEntry::id)
                .isEqualTo("rf_123");
        assertThat(resumed.paymentSessionId()).isEqualTo("ps_123");
        assertCommonRequest(requestFactory.takeRequest(), "GET", "/refunds/v1/ps_123");
        MockClientHttpRequest resumeRequest = requestFactory.takeRequest();
        assertCommonRequest(resumeRequest, "POST", "/refunds/v1/ps_123/resume");
        assertThat(resumeRequest.getBodyAsBytes()).isEmpty();
    }

    @Test
    void rejectsRefundStatusWithoutRequiredClientId() {
        requestFactory.enqueue(200, """
                {
                  "paymentSessionId":"ps_123","status":"refundable",
                  "originalAmount":33000,"currency":"KRW","refundableAmount":33000,
                  "productName":"30분 상담","canCreateRefund":true,"refunds":[]
                }
                """);

        assertThatThrownBy(() -> gateway.getRefundStatus("ps_123"))
                .isInstanceOfSatisfying(PaymentGatewayException.class, exception -> {
                    assertThat(exception.code()).isEqualTo("POINT3_INVALID_REFUND_STATUS");
                    assertThat(exception.uncertain()).isTrue();
                });
    }

    @Test
    void mapsGenericResultErrorEnvelopeAndTreatsRetryableRefundConflictAsUncertain() {
        requestFactory.enqueue(409, """
                {
                  "status":409,"timestamp":"2026-09-10T00:00:00Z",
                  "result":{"code":"ACTIVE_REQUEST_EXISTS","message":"기존 환불 처리 중","details":null}
                }
                """);

        assertThatThrownBy(() -> gateway.createRefund(
                "ps_123", "refund-key-123", 11_000, 0, 1_000, "고객 취소"))
                .isInstanceOfSatisfying(PaymentGatewayException.class, exception -> {
                    assertThat(exception.httpStatus()).isEqualTo(409);
                    assertThat(exception.code()).isEqualTo("ACTIVE_REQUEST_EXISTS");
                    assertThat(exception).hasMessage("기존 환불 처리 중");
                    assertThat(exception.uncertain()).isTrue();
                });
    }

    @Test
    void mapsCaptureSpecificErrorEnvelope() {
        requestFactory.enqueue(404, """
                {
                  "error":{"type":"notFoundError","code":"resourceMissing",
                  "message":"payment session was not found"}
                }
                """);

        assertThatThrownBy(() -> gateway.capture("ps_missing"))
                .isInstanceOfSatisfying(PaymentGatewayException.class, exception -> {
                    assertThat(exception.httpStatus()).isEqualTo(404);
                    assertThat(exception.code()).isEqualTo("resourceMissing");
                    assertThat(exception).hasMessage("payment session was not found");
                    assertThat(exception.uncertain()).isFalse();
                });
    }

    @Test
    void rejectsResponseWhoseSessionIdDoesNotMatchRequest() {
        requestFactory.enqueue(200, """
                {"id":"ps_other","status":"captured","outcome":
                {"type":"succeeded","code":"PAYMENT_CAPTURED","message":"완료"},
                "committedAt":"2026-09-10T00:00:00Z"}
                """);

        assertThatThrownBy(() -> gateway.capture("ps_123"))
                .isInstanceOfSatisfying(PaymentGatewayException.class, exception -> {
                    assertThat(exception.code()).isEqualTo("POINT3_SESSION_MISMATCH");
                    assertThat(exception.uncertain()).isTrue();
                });
    }

    private void assertCommonRequest(MockClientHttpRequest request, String method, String path) {
        assertThat(request.getMethod()).isEqualTo(HttpMethod.valueOf(method));
        assertThat(request.getURI().getRawPath()).isEqualTo(path);
        assertThat(request.getHeaders().getFirst("Authorization")).isEqualTo("Bearer " + ACCESS_TOKEN);
    }

    private record StubResponse(int status, byte[] body) {}

    private static final class StubRequestFactory implements ClientHttpRequestFactory {
        private final Queue<StubResponse> responses = new ConcurrentLinkedQueue<>();
        private final LinkedBlockingQueue<MockClientHttpRequest> requests = new LinkedBlockingQueue<>();

        void enqueue(int status, String body) {
            responses.add(new StubResponse(status, body.getBytes(StandardCharsets.UTF_8)));
        }

        MockClientHttpRequest takeRequest() throws InterruptedException {
            MockClientHttpRequest request = requests.poll(2, TimeUnit.SECONDS);
            assertThat(request).as("P3 fake client가 받은 요청").isNotNull();
            return request;
        }

        @Override
        public MockClientHttpRequest createRequest(URI uri, HttpMethod httpMethod) throws IOException {
            StubResponse response = responses.poll();
            if (response == null) response = new StubResponse(500, "{}".getBytes(StandardCharsets.UTF_8));
            MockClientHttpResponse clientResponse = new MockClientHttpResponse(response.body(), response.status());
            clientResponse.getHeaders().setContentType(MediaType.APPLICATION_JSON);
            MockClientHttpRequest request = new MockClientHttpRequest(httpMethod, uri);
            request.setResponse(clientResponse);
            requests.add(request);
            return request;
        }
    }
}
