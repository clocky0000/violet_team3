package com.violet.backend.payment.repository;

import com.violet.backend.payment.domain.PaymentFortune;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface PaymentFortuneRepository extends JpaRepository<PaymentFortune, Long> {
    Optional<PaymentFortune> findByPaymentId(Long paymentId);
}
