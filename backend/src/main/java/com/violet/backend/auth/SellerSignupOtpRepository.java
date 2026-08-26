package com.violet.backend.auth;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface SellerSignupOtpRepository extends JpaRepository<SellerSignupOtp, Long> {
    Optional<SellerSignupOtp> findTopByTargetPhoneAndUsedFalseOrderByCreatedAtDesc(String targetPhone);
}
