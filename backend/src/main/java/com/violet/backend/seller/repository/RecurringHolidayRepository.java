package com.violet.backend.seller.repository;

import com.violet.backend.seller.domain.RecurringHoliday;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface RecurringHolidayRepository extends JpaRepository<RecurringHoliday, Long> {
    List<RecurringHoliday> findBySellerIdOrderByDayOfWeekAsc(Long sellerId);
    List<RecurringHoliday> findBySellerIdAndActiveTrueOrderByDayOfWeekAsc(Long sellerId);
    Optional<RecurringHoliday> findBySellerIdAndDayOfWeek(Long sellerId, Short dayOfWeek);
    boolean existsBySellerIdAndDayOfWeek(Long sellerId, Short dayOfWeek);
}
