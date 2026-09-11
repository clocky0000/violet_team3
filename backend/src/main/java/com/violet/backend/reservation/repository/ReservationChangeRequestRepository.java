package com.violet.backend.reservation.repository;

import com.violet.backend.reservation.domain.ReservationChangeRequest;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface ReservationChangeRequestRepository extends JpaRepository<ReservationChangeRequest, Long> {
    List<ReservationChangeRequest> findByReservationIdOrderByRequestedAtDesc(Long reservationId);
    List<ReservationChangeRequest> findByStatusOrderByRequestedAtDesc(String status);
    List<ReservationChangeRequest> findByRequestTypeOrderByRequestedAtDesc(String requestType);
    List<ReservationChangeRequest> findByRequestTypeAndStatusOrderByRequestedAtDesc(String requestType, String status);
    boolean existsByReservationIdAndRequestTypeAndStatus(Long reservationId, String requestType, String status);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select request from ReservationChangeRequest request where request.id = :id")
    Optional<ReservationChangeRequest> findByIdForUpdate(@Param("id") Long id);
}
