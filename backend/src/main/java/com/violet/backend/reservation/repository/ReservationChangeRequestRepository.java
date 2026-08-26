package com.violet.backend.reservation.repository;
import com.violet.backend.reservation.domain.ReservationChangeRequest; import org.springframework.data.jpa.repository.JpaRepository; import java.util.List;
public interface ReservationChangeRequestRepository extends JpaRepository<ReservationChangeRequest,Long>{List<ReservationChangeRequest> findByReservationIdOrderByRequestedAtDesc(Long reservationId); List<ReservationChangeRequest> findByStatusOrderByRequestedAtDesc(String status);}
