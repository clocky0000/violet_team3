package com.violet.backend.seller.repository;
import com.violet.backend.seller.domain.WeeklySchedule; import org.springframework.data.jpa.repository.JpaRepository; import java.util.List;
public interface WeeklyScheduleRepository extends JpaRepository<WeeklySchedule,Long>{List<WeeklySchedule> findBySellerIdAndActiveTrueOrderByDayOfWeekAscStartTimeAsc(Long sellerId); void deleteBySellerId(Long sellerId);}
