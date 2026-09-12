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

    @Query("select request from ReservationChangeRequest request join Reservation reservation " +
            "on reservation.reservationId = request.reservationId " +
            "where reservation.sellerId = :sellerId and request.requestType = :requestType " +
            "order by request.requestedAt desc")
    List<ReservationChangeRequest> findSellerRequests(@Param("sellerId") Long sellerId,
                                                      @Param("requestType") String requestType);

    @Query("select request from ReservationChangeRequest request join Reservation reservation " +
            "on reservation.reservationId = request.reservationId " +
            "where reservation.sellerId = :sellerId and request.requestType = :requestType " +
            "and request.status = :status order by request.requestedAt desc")
    List<ReservationChangeRequest> findSellerRequests(@Param("sellerId") Long sellerId,
                                                      @Param("requestType") String requestType,
                                                      @Param("status") String status);

    @Query("select count(request) from ReservationChangeRequest request join Reservation reservation " +
            "on reservation.reservationId = request.reservationId " +
            "where reservation.sellerId = :sellerId and request.requestType = :requestType " +
            "and request.status = :status")
    long countSellerRequests(@Param("sellerId") Long sellerId,
                             @Param("requestType") String requestType,
                             @Param("status") String status);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select request from ReservationChangeRequest request where request.id = :id")
    Optional<ReservationChangeRequest> findByIdForUpdate(@Param("id") Long id);
}
