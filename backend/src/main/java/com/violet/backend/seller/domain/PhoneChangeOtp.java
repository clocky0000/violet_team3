package com.violet.backend.seller.domain;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "seller_phone_change_otp")
public class PhoneChangeOtp {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "seller_phone_change_otp_id") private Long id;
    @Column(name = "seller_id", nullable = false) private Long sellerId;
    @Column(name = "target_phone", nullable = false) private String targetPhone;
    @Column(name = "code_hash", nullable = false) private String codeHash;
    @Column(name = "expires_at", nullable = false) private LocalDateTime expiresAt;
    @Column(nullable = false) private short attempts;
    @Column(name = "is_used", nullable = false) private boolean used;
    @Column(name = "created_at", nullable = false) private LocalDateTime createdAt;

    protected PhoneChangeOtp() {}

    public static PhoneChangeOtp create(Long sellerId, String targetPhone, String codeHash, LocalDateTime expiresAt) {
        PhoneChangeOtp otp = new PhoneChangeOtp();
        otp.sellerId = sellerId;
        otp.targetPhone = targetPhone;
        otp.codeHash = codeHash;
        otp.expiresAt = expiresAt;
        otp.attempts = 0;
        otp.used = false;
        otp.createdAt = LocalDateTime.now();
        return otp;
    }

    public String getTargetPhone() { return targetPhone; }
    public String getCodeHash() { return codeHash; }
    public LocalDateTime getExpiresAt() { return expiresAt; }
    public short getAttempts() { return attempts; }
    public boolean isUsed() { return used; }
    public void increaseAttempts() { attempts++; }
    public void markUsed() { used = true; }
}
