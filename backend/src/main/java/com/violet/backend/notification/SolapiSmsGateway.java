package com.violet.backend.notification;

import com.fasterxml.jackson.databind.JsonNode;
import com.violet.backend.config.SolapiProperties;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.HexFormat;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Component
public class SolapiSmsGateway {
    private final SolapiProperties properties;
    private final RestClient client;

    public SolapiSmsGateway(SolapiProperties properties, RestClient.Builder builder) {
        this.properties = properties;
        this.client = builder.build();
    }

    public String send(String recipientPhone, String text) {
        if (properties.apiKey() == null || properties.apiKey().isBlank()) throw new IllegalStateException("SOLAPI API Key가 설정되지 않았습니다.");
        if (properties.apiSecret() == null || properties.apiSecret().isBlank()) throw new IllegalStateException("SOLAPI API Secret이 설정되지 않았습니다.");
        if (properties.senderPhone() == null || properties.senderPhone().isBlank()) throw new IllegalStateException("SOLAPI 발신번호가 설정되지 않았습니다.");

        Map<String, Object> message = new LinkedHashMap<>();
        message.put("to", recipientPhone);
        message.put("from", properties.senderPhone());
        message.put("text", text);
        message.put("autoTypeDetect", properties.autoTypeDetect());
        if (!properties.autoTypeDetect()) message.put("type", "SMS");

        Map<String, Object> body = new LinkedHashMap<>();
        body.put("messages", List.of(message));
        JsonNode response = client.post()
                .uri(properties.apiUrl())
                .contentType(MediaType.APPLICATION_JSON)
                .header("Authorization", authorizationHeader())
                .body(body)
                .retrieve()
                .body(JsonNode.class);
        if (response == null) throw new IllegalStateException("SOLAPI 응답이 비어 있습니다.");
        JsonNode failedMessages = response.get("failedMessageList");
        if (failedMessages != null && failedMessages.isArray() && !failedMessages.isEmpty()) {
            JsonNode failed = failedMessages.get(0);
            throw new IllegalStateException("SOLAPI 메시지 접수 실패: " + failed.path("statusMessage").asText("알 수 없는 오류"));
        }
        JsonNode groupInfo = response.get("groupInfo");
        if (groupInfo != null) {
            JsonNode groupId = groupInfo.get("groupId");
            if (groupId != null && !groupId.isNull() && !groupId.asText().isBlank()) return groupId.asText();
        }
        JsonNode groupId = response.get("groupId");
        if (groupId != null && !groupId.isNull() && !groupId.asText().isBlank()) return groupId.asText();
        JsonNode messageList = response.get("messageList");
        if (messageList != null && messageList.isArray() && !messageList.isEmpty()) {
            JsonNode messageId = messageList.get(0).get("messageId");
            if (messageId != null && !messageId.isNull() && !messageId.asText().isBlank()) return messageId.asText();
        } else if (messageList != null && messageList.isObject()) {
            var messages = messageList.elements();
            if (messages.hasNext()) {
                JsonNode messageId = messages.next().get("messageId");
                if (messageId != null && !messageId.isNull() && !messageId.asText().isBlank()) return messageId.asText();
            }
        }
        JsonNode resultList = response.get("resultList");
        if (resultList != null && resultList.isArray() && !resultList.isEmpty()) {
            JsonNode messageId = resultList.get(0).get("messageId");
            if (messageId != null && !messageId.isNull() && !messageId.asText().isBlank()) return messageId.asText();
        }
        return null;
    }

    private String authorizationHeader() {
        try {
            String dateTime = Instant.now().toString();
            String salt = UUID.randomUUID().toString().replace("-", "");
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(properties.apiSecret().getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            String signature = HexFormat.of().formatHex(mac.doFinal((dateTime + salt).getBytes(StandardCharsets.UTF_8)));
            return "HMAC-SHA256 apiKey=%s, date=%s, salt=%s, signature=%s".formatted(properties.apiKey(), dateTime, salt, signature);
        } catch (Exception e) {
            throw new IllegalStateException("SOLAPI 인증 헤더를 만들 수 없습니다.", e);
        }
    }
}
