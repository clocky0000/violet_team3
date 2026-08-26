package com.violet.backend.auth;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public final class AuthDtos {
    private AuthDtos() {}
    public record SignupRequest(@NotBlank String phoneNumber, @NotBlank @Size(min=8, max=72) String password,
                                @NotBlank @Size(max=50) String displayName, boolean agreedTerms, boolean agreedPrivacy,
                                @NotBlank @Size(min=6, max=6) String otpCode) {}
    public record SignupOtpRequest(@NotBlank String phoneNumber) {}
    public record SignupOtpResponse(String message, java.time.LocalDateTime expiresAt) {}
    public record LoginRequest(@NotBlank String phoneNumber, @NotBlank String password) {}
    public record AuthResponse(Long sellerId, String phoneNumber, String displayName, String publicSlug, String accessToken) {}
}
