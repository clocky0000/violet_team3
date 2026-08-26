package com.violet.backend.payment.repository;

import com.violet.backend.payment.domain.Payment;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PaymentRepository extends JpaRepository<Payment, Long> {
    Optional<Payment> findTopByReservationIdOrderByCreatedAtDesc(Long reservationId);
    List<Payment> findByReservationIdOrderByCreatedAtDesc(Long reservationId);
}
