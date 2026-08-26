package com.violet.backend.notification.repository;
import com.violet.backend.notification.domain.Notification; import org.springframework.data.jpa.repository.JpaRepository; import java.util.List;
public interface NotificationRepository extends JpaRepository<Notification,Long>{List<Notification> findByReservationIdOrderByRequestedAtDesc(Long reservationId);}
