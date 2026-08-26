package com.violet.backend.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "solapi.sms")
public record SolapiProperties(boolean enabled, String provider, String apiUrl, String apiKey,
                               String apiSecret, String senderPhone, boolean autoTypeDetect) {}
