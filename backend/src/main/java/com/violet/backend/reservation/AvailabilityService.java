package com.violet.backend.reservation;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.common.NotFoundException;
import com.violet.backend.reservation.domain.Product;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.repository.ProductOptionRepository;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
import com.violet.backend.seller.domain.Seller;
import com.violet.backend.seller.domain.WeeklySchedule;
import com.violet.backend.seller.repository.HolidayRepository;
import com.violet.backend.seller.repository.RecurringHolidayRepository;
import com.violet.backend.seller.repository.SellerRepository;
import com.violet.backend.seller.repository.WeeklyScheduleRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Service
public class AvailabilityService {
    private static final List<String> BLOCKING_STATUSES = List.of("결제대기", "승인대기", "예약확정");

    private final SellerRepository sellers;
    private final ProductRepository products;
    private final ProductOptionRepository options;
    private final WeeklyScheduleRepository schedules;
    private final HolidayRepository holidays;
    private final RecurringHolidayRepository recurringHolidays;
    private final ReservationRepository reservations;

    public AvailabilityService(SellerRepository sellers,
                               ProductRepository products,
                               ProductOptionRepository options,
                               WeeklyScheduleRepository schedules,
                               HolidayRepository holidays,
                               RecurringHolidayRepository recurringHolidays,
                               ReservationRepository reservations) {
        this.sellers = sellers;
        this.products = products;
        this.options = options;
        this.schedules = schedules;
        this.holidays = holidays;
        this.recurringHolidays = recurringHolidays;
        this.reservations = reservations;
    }

    @Transactional
    public Seller lockSeller(Long sellerId) {
        return sellers.findByIdForUpdate(sellerId)
                .orElseThrow(() -> new NotFoundException("셀러를 찾을 수 없습니다."));
    }

    @Transactional(readOnly = true)
    public int slotIntervalMinutes(Long sellerId) {
        List<Short> activeDurations = new ArrayList<>();
        for (Product product : products.findBySellerIdOrderByDisplayOrderAsc(sellerId)) {
            if (!product.isActive() || !"시간제".equals(product.getProductType())) continue;
            options.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(product.getProductId())
                    .forEach(option -> activeDurations.add(option.getDurationMin()));
        }
        if (activeDurations.isEmpty()) return 15;
        return activeDurations.stream().allMatch(duration -> duration % 15 == 0) ? 15 : 10;
    }

    @Transactional(readOnly = true)
    public List<SlotCandidate> slots(Long sellerId, LocalDate date, short durationMinutes) {
        return slots(sellerId, date, durationMinutes, null);
    }

    @Transactional(readOnly = true)
    public List<SlotCandidate> slots(Long sellerId, LocalDate date, short durationMinutes, Long ignoredReservationId) {
        validateDuration(durationMinutes);
        if (date == null || date.isBefore(LocalDate.now())) return List.of();
        if (isHoliday(sellerId, date)) return List.of();

        int intervalMinutes = slotIntervalMinutes(sellerId);
        List<Reservation> booked = reservations
                .findBySellerIdAndReservedDateBetweenOrderByReservedDateAscReservedTimeAsc(
                        sellerId, date.minusDays(1), date.plusDays(1))
                .stream()
                .filter(reservation -> ignoredReservationId == null
                        || !ignoredReservationId.equals(reservation.getReservationId()))
                .filter(reservation -> BLOCKING_STATUSES.contains(reservation.getStatus()))
                .filter(reservation -> !reservation.isPaymentExpired(LocalDateTime.now()))
                .filter(reservation -> reservation.getReservedTime() != null && reservation.getDurationMin() != null)
                .toList();

        Map<LocalDateTime, SlotCandidate> unique = new LinkedHashMap<>();
        for (ScheduleWindow window : scheduleWindowsForDate(sellerId, date)) {
            for (LocalDateTime start = window.start();
                 !start.plusMinutes(durationMinutes).isAfter(window.end());
                 start = start.plusMinutes(intervalMinutes)) {
                if (!start.toLocalDate().equals(date)) continue;
                if (!start.isAfter(LocalDateTime.now())) continue;
                LocalDateTime end = start.plusMinutes(durationMinutes);
                LocalDateTime candidateStart = start;
                boolean available = booked.stream().noneMatch(reservation -> overlaps(candidateStart, end, reservation));
                unique.putIfAbsent(start, new SlotCandidate(start, end, durationMinutes, available,
                        available ? null : "이미 예약된 시간"));
            }
        }
        return unique.values().stream()
                .sorted(Comparator.comparing(SlotCandidate::start))
                .toList();
    }

    @Transactional(readOnly = true)
    public void requireBookable(Long sellerId, LocalDate date, LocalTime time,
                                short durationMinutes, Long ignoredReservationId) {
        if (date == null || time == null) throw new BadRequestException("예약 날짜와 시간을 입력해 주세요.");
        if (!date.atTime(time).isAfter(LocalDateTime.now())) throw new BadRequestException("지난 날짜나 시간에는 예약할 수 없습니다.");
        if (isHoliday(sellerId, date)) throw new BadRequestException("해당 날짜는 휴무일입니다.");
        LocalDateTime requestedStart = date.atTime(time);
        SlotCandidate candidate = slots(sellerId, date, durationMinutes, ignoredReservationId).stream()
                .filter(slot -> slot.start().equals(requestedStart))
                .findFirst()
                .orElseThrow(() -> new BadRequestException("선택할 수 없는 예약 시작 시간입니다."));
        if (!candidate.available()) throw new BadRequestException(candidate.reason());
    }

    @Transactional(readOnly = true)
    public void requireBookableDate(Long sellerId, LocalDate date) {
        if (date == null) throw new BadRequestException("예약 날짜를 입력해 주세요.");
        if (date.isBefore(LocalDate.now())) throw new BadRequestException("지난 날짜에는 예약할 수 없습니다.");
        if (isHoliday(sellerId, date)) throw new BadRequestException("해당 날짜는 휴무일입니다.");
    }

    @Transactional(readOnly = true)
    public void ensureDateHasNoExistingBookings(Long sellerId, LocalDate date) {
        boolean exists = futureBlockingReservations(sellerId).stream()
                .anyMatch(reservation -> reservation.getReservedDate().equals(date));
        if (exists) throw settingsConflict(date);
    }

    @Transactional(readOnly = true)
    public void ensureWeekdaysHaveNoExistingBookings(Long sellerId, Set<Short> daysOfWeek) {
        futureBlockingReservations(sellerId).stream()
                .filter(reservation -> daysOfWeek.contains((short) reservation.getReservedDate().getDayOfWeek().getValue()))
                .findFirst()
                .ifPresent(reservation -> { throw settingsConflict(reservation.getReservedDate()); });
    }

    @Transactional(readOnly = true)
    public void ensureSchedulesKeepExistingBookings(Long sellerId, List<ScheduleSpec> candidateSchedules) {
        futureBlockingReservations(sellerId).stream()
                .filter(reservation -> reservation.getReservedTime() != null && reservation.getDurationMin() != null)
                .filter(reservation -> !fitsAny(candidateSchedules, reservation))
                .findFirst()
                .ifPresent(reservation -> { throw settingsConflict(reservation.getReservedDate()); });
    }

    @Transactional(readOnly = true)
    public boolean isHoliday(Long sellerId, LocalDate date) {
        return holidays.existsBySellerIdAndHolidayDateAndActiveTrue(sellerId, date)
                || recurringHolidays.findBySellerIdAndActiveTrueOrderByDayOfWeekAsc(sellerId).stream()
                .anyMatch(holiday -> holiday.getDayOfWeek() == (short) date.getDayOfWeek().getValue());
    }

    private List<ScheduleWindow> scheduleWindowsForDate(Long sellerId, LocalDate date) {
        LocalDate previousDate = date.minusDays(1);
        List<ScheduleWindow> result = new ArrayList<>();
        boolean previousDateIsHoliday = isHoliday(sellerId, previousDate);
        for (WeeklySchedule schedule : schedules.findBySellerIdAndActiveTrueOrderByDayOfWeekAscStartTimeAsc(sellerId)) {
            if (schedule.getDayOfWeek() == (short) date.getDayOfWeek().getValue()) {
                result.add(toWindow(schedule, date));
            }
            if (schedule.isEndNextDay()
                    && !previousDateIsHoliday
                    && schedule.getDayOfWeek() == (short) previousDate.getDayOfWeek().getValue()) {
                result.add(toWindow(schedule, previousDate));
            }
        }
        return result;
    }

    private ScheduleWindow toWindow(WeeklySchedule schedule, LocalDate scheduleDate) {
        LocalDateTime start = scheduleDate.atTime(schedule.getStartTime());
        LocalDate endDate = schedule.isEndNextDay() ? scheduleDate.plusDays(1) : scheduleDate;
        return new ScheduleWindow(start, endDate.atTime(schedule.getEndTime()));
    }

    private boolean overlaps(LocalDateTime start, LocalDateTime end, Reservation reservation) {
        LocalDateTime otherStart = reservation.getReservedDate().atTime(reservation.getReservedTime());
        LocalDateTime otherEnd = otherStart.plusMinutes(reservation.getDurationMin());
        return start.isBefore(otherEnd) && otherStart.isBefore(end);
    }

    private List<Reservation> futureBlockingReservations(Long sellerId) {
        return reservations.findBySellerIdAndStatusInAndReservedDateGreaterThanEqualOrderByReservedDateAscReservedTimeAsc(
                sellerId, BLOCKING_STATUSES, LocalDate.now()).stream()
                .filter(reservation -> !reservation.isPaymentExpired(LocalDateTime.now()))
                .toList();
    }

    private boolean fitsAny(List<ScheduleSpec> candidates, Reservation reservation) {
        LocalDateTime reservationStart = reservation.getReservedDate().atTime(reservation.getReservedTime());
        LocalDateTime reservationEnd = reservationStart.plusMinutes(reservation.getDurationMin());
        LocalDate reservationDate = reservation.getReservedDate();
        LocalDate previousDate = reservationDate.minusDays(1);
        for (ScheduleSpec candidate : candidates) {
            if (candidate.dayOfWeek() == (short) reservationDate.getDayOfWeek().getValue()
                    && contains(candidate, reservationDate, reservationStart, reservationEnd)) return true;
            if (candidate.endNextDay()
                    && candidate.dayOfWeek() == (short) previousDate.getDayOfWeek().getValue()
                    && contains(candidate, previousDate, reservationStart, reservationEnd)) return true;
        }
        return false;
    }

    private boolean contains(ScheduleSpec candidate, LocalDate originDate,
                             LocalDateTime reservationStart, LocalDateTime reservationEnd) {
        LocalDateTime scheduleStart = originDate.atTime(candidate.startTime());
        LocalDate scheduleEndDate = candidate.endNextDay() ? originDate.plusDays(1) : originDate;
        LocalDateTime scheduleEnd = scheduleEndDate.atTime(candidate.endTime());
        return !reservationStart.isBefore(scheduleStart) && !reservationEnd.isAfter(scheduleEnd);
    }

    private BadRequestException settingsConflict(LocalDate date) {
        return new BadRequestException("처리 중인 예약과 겹치는 설정입니다. 먼저 해당 예약을 처리해 주세요. (" + date + ")");
    }

    private void validateDuration(short durationMinutes) {
        if (durationMinutes < 5 || durationMinutes > 1440 || durationMinutes % 5 != 0) {
            throw new BadRequestException("상담 시간은 5분부터 1440분까지 5분 단위로 입력해 주세요.");
        }
    }

    private record ScheduleWindow(LocalDateTime start, LocalDateTime end) {}

    public record ScheduleSpec(short dayOfWeek, LocalTime startTime, LocalTime endTime, boolean endNextDay) {}

    public record SlotCandidate(
            LocalDateTime start,
            LocalDateTime end,
            short durationMinutes,
            boolean available,
            String reason
    ) {}
}
