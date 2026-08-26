package com.violet.backend.seller.repository;

import com.violet.backend.seller.domain.PhoneChangeOtp;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface PhoneChangeOtpRepository extends JpaRepository<PhoneChangeOtp, Long> {
    Optional<PhoneChangeOtp> findTopBySellerIdAndTargetPhoneAndUsedFalseOrderByCreatedAtDesc(Long sellerId, String targetPhone);
}
