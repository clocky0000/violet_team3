package com.violet.backend.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "app")
public record AppProperties(String publicBaseUrl, String timezone, String accessTokenSecret, long accessTokenTtlMinutes) {}
