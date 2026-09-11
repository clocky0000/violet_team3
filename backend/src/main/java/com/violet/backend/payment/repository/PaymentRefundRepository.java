package com.violet.backend.payment.repository;

import com.violet.backend.payment.domain.PaymentRefund;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PaymentRefundRepository extends JpaRepository<PaymentRefund, Long> {
    List<PaymentRefund> findByPaymentIdOrderByRequestedAtDesc(Long paymentId);
    Optional<PaymentRefund> findTopByPaymentIdAndStatusOrderByRequestedAtDesc(Long paymentId, String status);
    Optional<PaymentRefund> findByProviderRefundId(String providerRefundId);
}
