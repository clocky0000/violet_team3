package com.violet.backend.reservation.repository;

import com.violet.backend.reservation.domain.Reservation;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ReservationRepository extends JpaRepository<Reservation, Long> {
    java.util.Optional<Reservation> findByOrderCodeAndAccessTokenHash(String orderCode,String accessTokenHash);
    java.util.List<Reservation> findBySellerIdAndReservedDateBetweenOrderByReservedDateAscReservedTimeAsc(Long sellerId,java.time.LocalDate from,java.time.LocalDate to);
    java.util.List<Reservation> findBySellerIdAndStatusOrderByRequestedAtDesc(Long sellerId,String status);
    java.util.List<Reservation> findByCustomerIdOrderByRequestedAtDesc(Long customerId);
    java.util.List<Reservation> findBySellerIdOrderByRequestedAtDesc(Long sellerId);
    boolean existsBySellerIdAndReservedDateAndReservedTimeAndStatusIn(Long sellerId,java.time.LocalDate date,java.time.LocalTime time,java.util.Collection<String> statuses);
}
