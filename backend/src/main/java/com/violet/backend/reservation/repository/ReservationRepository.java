package com.violet.backend.reservation.repository;

import com.violet.backend.reservation.domain.Reservation;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface ReservationRepository extends JpaRepository<Reservation, Long> {
    java.util.Optional<Reservation> findByOrderCode(String orderCode);
    java.util.Optional<Reservation> findByOrderCodeAndAccessTokenHash(String orderCode,String accessTokenHash);
    boolean existsByReservationIdAndAccessTokenHash(Long reservationId, String accessTokenHash);

    @Query("select r.reservationId from Reservation r where r.orderCode = :orderCode and r.accessTokenHash = :accessTokenHash")
    java.util.Optional<Long> findIdByOrderCodeAndAccessTokenHash(@Param("orderCode") String orderCode,
                                                                 @Param("accessTokenHash") String accessTokenHash);
    java.util.List<Reservation> findBySellerIdAndReservedDateBetweenOrderByReservedDateAscReservedTimeAsc(Long sellerId,java.time.LocalDate from,java.time.LocalDate to);
    java.util.List<Reservation> findBySellerIdAndStatusInAndReservedDateGreaterThanEqualOrderByReservedDateAscReservedTimeAsc(
            Long sellerId, java.util.Collection<String> statuses, java.time.LocalDate from);
    java.util.List<Reservation> findBySellerIdAndStatusOrderByRequestedAtDesc(Long sellerId,String status);
    java.util.List<Reservation> findByCustomerIdOrderByRequestedAtDesc(Long customerId);
    java.util.List<Reservation> findBySellerIdOrderByRequestedAtDesc(Long sellerId);
    long countBySellerIdAndStatus(Long sellerId, String status);

    @Query(value = "select reservation from Reservation reservation " +
            "where reservation.sellerId = :sellerId and reservation.status = :status " +
            "and (:productType is null or reservation.productTypeSnapshot = :productType) order by reservation.requestedAt desc",
            countQuery = "select count(reservation) from Reservation reservation " +
                    "where reservation.sellerId = :sellerId and reservation.status = :status " +
                    "and (:productType is null or reservation.productTypeSnapshot = :productType)")
    Page<Reservation> findApplications(@Param("sellerId") Long sellerId,
                                       @Param("status") String status,
                                       @Param("productType") String productType,
                                       Pageable pageable);
    boolean existsBySellerIdAndReservedDateAndReservedTimeAndStatusIn(Long sellerId,java.time.LocalDate date,java.time.LocalTime time,java.util.Collection<String> statuses);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select r from Reservation r where r.reservationId = :reservationId")
    java.util.Optional<Reservation> findByIdForUpdate(@Param("reservationId") Long reservationId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select r from Reservation r where r.productId = :productId order by r.reservationId")
    java.util.List<Reservation> findByProductIdForUpdate(@Param("productId") Long productId);
}
