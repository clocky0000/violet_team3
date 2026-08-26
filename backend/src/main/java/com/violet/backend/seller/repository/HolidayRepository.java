package com.violet.backend.seller.repository;
import com.violet.backend.seller.domain.Holiday; import org.springframework.data.jpa.repository.JpaRepository; import java.time.LocalDate; import java.util.List;
public interface HolidayRepository extends JpaRepository<Holiday,Long>{List<Holiday> findBySellerIdAndHolidayDateBetweenOrderByHolidayDateAsc(Long sellerId,LocalDate from,LocalDate to); boolean existsBySellerIdAndHolidayDate(Long sellerId,LocalDate date); boolean existsBySellerIdAndHolidayDateAndActiveTrue(Long sellerId,LocalDate date);}
