package com.violet.backend.payment.repository;

import com.violet.backend.payment.domain.Payment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import jakarta.persistence.LockModeType;

import java.util.List;
import java.util.Optional;

public interface PaymentRepository extends JpaRepository<Payment, Long> {
    Optional<Payment> findTopByReservationIdOrderByCreatedAtDesc(Long reservationId);
    List<Payment> findByReservationIdOrderByCreatedAtDesc(Long reservationId);

    @Query("select p.reservationId from Payment p where p.paymentId = :paymentId")
    Optional<Long> findReservationIdByPaymentId(@Param("paymentId") Long paymentId);

    @Query(value = "select payment_id from payment where reservation_id = :reservationId "
            + "order by created_at desc, payment_id desc limit 1", nativeQuery = true)
    Optional<Long> findLatestPaymentId(@Param("reservationId") Long reservationId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select p from Payment p where p.paymentId = :paymentId")
    Optional<Payment> findByIdForUpdate(@Param("paymentId") Long paymentId);
}
