package com.violet.backend.auth;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "seller_signup_otp")
public class SellerSignupOtp {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "seller_signup_otp_id") private Long id;
    @Column(name = "target_phone", nullable = false) private String targetPhone;
    @Column(name = "code_hash", nullable = false) private String codeHash;
    @Column(name = "expires_at", nullable = false) private LocalDateTime expiresAt;
    @Column(nullable = false) private short attempts;
    @Column(name = "is_used", nullable = false) private boolean used;
    @Column(name = "created_at", nullable = false) private LocalDateTime createdAt;
    protected SellerSignupOtp() {}
    public static SellerSignupOtp create(String phone, String hash, LocalDateTime expiresAt) { SellerSignupOtp otp = new SellerSignupOtp(); otp.targetPhone=phone; otp.codeHash=hash; otp.expiresAt=expiresAt; otp.createdAt=LocalDateTime.now(); return otp; }
    public String getCodeHash(){return codeHash;} public LocalDateTime getExpiresAt(){return expiresAt;} public short getAttempts(){return attempts;} public void increaseAttempts(){attempts++;} public void markUsed(){used=true;}
}
