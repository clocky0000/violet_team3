package com.violet.backend.seller;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.time.LocalDateTime;

public final class AccountDtos {
    private AccountDtos() {}

    public record AccountView(Long sellerId, String phoneNumber, String displayName, LocalDateTime joinedAt) {}
    public record PhoneChangeRequest(@NotBlank String newPhone) {}
    public record PhoneVerifyRequest(@NotBlank String newPhone, @NotBlank @Size(min = 6, max = 6) String code) {}
    public record PasswordChangeRequest(@NotBlank String currentPassword, @NotBlank @Size(min = 8, max = 72) String newPassword) {}
    public record PhoneChangeResponse(String message, LocalDateTime expiresAt) {}
}
