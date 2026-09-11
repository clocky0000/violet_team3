package com.violet.backend.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

import java.time.Duration;

@ConfigurationProperties(prefix = "point3")
public record Point3Properties(String apiUrl, String clientId, String accessToken,
                               Duration connectTimeout, Duration readTimeout) {
    public String normalizedApiUrl() {
        if (apiUrl == null || apiUrl.isBlank()) return "https://api.point3.io";
        return apiUrl.endsWith("/") ? apiUrl.substring(0, apiUrl.length() - 1) : apiUrl;
    }

    public String requiredAccessToken() {
        if (accessToken == null || accessToken.isBlank()) {
            throw new IllegalStateException("POINT3_ACCESS_TOKEN 설정이 필요합니다.");
        }
        return accessToken;
    }

    public String requiredClientId() {
        if (clientId == null || clientId.isBlank()) {
            throw new IllegalStateException("POINT3_CLIENT_ID 설정이 필요합니다.");
        }
        return clientId;
    }

    public Duration normalizedConnectTimeout() {
        return connectTimeout == null ? Duration.ofSeconds(3) : connectTimeout;
    }

    public Duration normalizedReadTimeout() {
        return readTimeout == null ? Duration.ofSeconds(10) : readTimeout;
    }
}
