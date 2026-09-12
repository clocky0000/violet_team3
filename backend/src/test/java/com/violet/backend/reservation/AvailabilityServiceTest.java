package com.violet.backend.reservation;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.reservation.domain.Product;
import com.violet.backend.reservation.domain.ProductOption;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.repository.ProductOptionRepository;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
import com.violet.backend.seller.domain.WeeklySchedule;
import com.violet.backend.seller.repository.HolidayRepository;
import com.violet.backend.seller.repository.RecurringHolidayRepository;
import com.violet.backend.seller.repository.SellerRepository;
import com.violet.backend.seller.repository.WeeklyScheduleRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.temporal.TemporalAdjusters;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class AvailabilityServiceTest {
    private static final long SELLER_ID = 1L;

    private ProductRepository products;
    private ProductOptionRepository options;
    private WeeklyScheduleRepository schedules;
    private HolidayRepository holidays;
    private RecurringHolidayRepository recurringHolidays;
    private ReservationRepository reservations;
    private AvailabilityService service;
    private Product product;

    @BeforeEach
    void setUp() {
        products = mock(ProductRepository.class);
        options = mock(ProductOptionRepository.class);
        schedules = mock(WeeklyScheduleRepository.class);
        holidays = mock(HolidayRepository.class);
        recurringHolidays = mock(RecurringHolidayRepository.class);
        reservations = mock(ReservationRepository.class);
        service = new AvailabilityService(mock(SellerRepository.class), products, options, schedules,
                holidays, recurringHolidays, reservations);

        product = mock(Product.class);
        when(product.isActive()).thenReturn(true);
        when(product.getProductType()).thenReturn("시간제");
        when(product.getProductId()).thenReturn(10L);
        when(products.findBySellerIdOrderByDisplayOrderAsc(SELLER_ID)).thenReturn(List.of(product));
    }

    @Test
    void usesFifteenMinuteGridWhenEveryActiveDurationIsMultipleOfFifteen() {
        List<ProductOption> activeOptions = List.of(
                option((short) 15), option((short) 30), option((short) 60));
        when(options.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(10L))
                .thenReturn(activeOptions);

        assertThat(service.slotIntervalMinutes(SELLER_ID)).isEqualTo(15);
    }

    @Test
    void usesTenMinuteGridWhenAnyActiveDurationIsNotMultipleOfFifteen() {
        List<ProductOption> activeOptions = List.of(
                option((short) 15), option((short) 30), option((short) 50));
        when(options.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(10L))
                .thenReturn(activeOptions);

        assertThat(service.slotIntervalMinutes(SELLER_ID)).isEqualTo(10);
    }

    @Test
    void exposesPreviousDaysOvernightScheduleOnActualCalendarDate() {
        LocalDate wednesday = LocalDate.now().plusWeeks(2).with(TemporalAdjusters.nextOrSame(java.time.DayOfWeek.WEDNESDAY));
        List<ProductOption> activeOptions = List.of(option((short) 20));
        when(options.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(10L))
                .thenReturn(activeOptions);
        when(holidays.existsBySellerIdAndHolidayDateAndActiveTrue(SELLER_ID, wednesday)).thenReturn(false);
        when(recurringHolidays.findBySellerIdAndActiveTrueOrderByDayOfWeekAsc(SELLER_ID)).thenReturn(List.of());
        when(schedules.findBySellerIdAndActiveTrueOrderByDayOfWeekAscStartTimeAsc(SELLER_ID))
                .thenReturn(List.of(WeeklySchedule.create(SELLER_ID, (short) 2,
                        LocalTime.of(20, 0), LocalTime.of(1, 0), true)));
        when(reservations.findBySellerIdAndReservedDateBetweenOrderByReservedDateAscReservedTimeAsc(
                SELLER_ID, wednesday.minusDays(1), wednesday.plusDays(1))).thenReturn(List.of());

        assertThat(service.slots(SELLER_ID, wednesday, (short) 20))
                .extracting(slot -> slot.start().toLocalTime())
                .containsExactly(LocalTime.of(0, 0), LocalTime.of(0, 10), LocalTime.of(0, 20),
                        LocalTime.of(0, 30), LocalTime.of(0, 40));
    }

    @Test
    void doesNotCarryAnOvernightScheduleOutOfAHoliday() {
        LocalDate wednesday = LocalDate.now().plusWeeks(2).with(TemporalAdjusters.nextOrSame(java.time.DayOfWeek.WEDNESDAY));
        List<ProductOption> activeOptions = List.of(option((short) 20));
        when(options.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(10L))
                .thenReturn(activeOptions);
        when(holidays.existsBySellerIdAndHolidayDateAndActiveTrue(SELLER_ID, wednesday)).thenReturn(false);
        when(holidays.existsBySellerIdAndHolidayDateAndActiveTrue(SELLER_ID, wednesday.minusDays(1))).thenReturn(true);
        when(recurringHolidays.findBySellerIdAndActiveTrueOrderByDayOfWeekAsc(SELLER_ID)).thenReturn(List.of());
        when(schedules.findBySellerIdAndActiveTrueOrderByDayOfWeekAscStartTimeAsc(SELLER_ID))
                .thenReturn(List.of(WeeklySchedule.create(SELLER_ID, (short) 2,
                        LocalTime.of(20, 0), LocalTime.of(1, 0), true)));
        when(reservations.findBySellerIdAndReservedDateBetweenOrderByReservedDateAscReservedTimeAsc(
                SELLER_ID, wednesday.minusDays(1), wednesday.plusDays(1))).thenReturn(List.of());

        assertThat(service.slots(SELLER_ID, wednesday, (short) 20)).isEmpty();
    }

    @Test
    void rejectsStartTimeThatIsNotOnTheExposedGrid() {
        LocalDate date = LocalDate.now().plusWeeks(2).with(TemporalAdjusters.nextOrSame(java.time.DayOfWeek.TUESDAY));
        List<ProductOption> activeOptions = List.of(option((short) 20));
        when(options.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(10L))
                .thenReturn(activeOptions);
        when(holidays.existsBySellerIdAndHolidayDateAndActiveTrue(SELLER_ID, date)).thenReturn(false);
        when(recurringHolidays.findBySellerIdAndActiveTrueOrderByDayOfWeekAsc(SELLER_ID)).thenReturn(List.of());
        when(schedules.findBySellerIdAndActiveTrueOrderByDayOfWeekAscStartTimeAsc(SELLER_ID))
                .thenReturn(List.of(WeeklySchedule.create(SELLER_ID, (short) 2,
                        LocalTime.of(20, 0), LocalTime.of(22, 0), false)));
        when(reservations.findBySellerIdAndReservedDateBetweenOrderByReservedDateAscReservedTimeAsc(
                SELLER_ID, date.minusDays(1), date.plusDays(1))).thenReturn(List.of());

        service.requireBookable(SELLER_ID, date, LocalTime.of(20, 10), (short) 20, null);
        assertThatThrownBy(() -> service.requireBookable(
                SELLER_ID, date, LocalTime.of(20, 5), (short) 20, null))
                .isInstanceOf(BadRequestException.class)
                .hasMessage("선택할 수 없는 예약 시작 시간입니다.");
    }

    @Test
    void refusesScheduleSettingsThatWouldInvalidateAnExistingBooking() {
        LocalDate bookedDate = LocalDate.now().plusDays(1);
        Reservation reservation = mock(Reservation.class);
        when(reservation.getReservedDate()).thenReturn(bookedDate);
        when(reservation.getReservedTime()).thenReturn(LocalTime.of(20, 0));
        when(reservation.getDurationMin()).thenReturn((short) 30);
        when(reservations.findBySellerIdAndStatusInAndReservedDateGreaterThanEqualOrderByReservedDateAscReservedTimeAsc(
                SELLER_ID, List.of("결제대기", "승인대기", "예약확정"), LocalDate.now()))
                .thenReturn(List.of(reservation));

        assertThatThrownBy(() -> service.ensureSchedulesKeepExistingBookings(SELLER_ID, List.of()))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining(bookedDate.toString());
    }

    @Test
    void neverExposesPastDates() {
        assertThat(service.slots(SELLER_ID, LocalDate.now().minusDays(1), (short) 30)).isEmpty();
        assertThatThrownBy(() -> service.requireBookableDate(SELLER_ID, LocalDate.now().minusDays(1)))
                .isInstanceOf(BadRequestException.class)
                .hasMessage("지난 날짜에는 예약할 수 없습니다.");
    }

    @Test
    void expiredPaymentHoldDoesNotBlockAnotherCustomer() {
        LocalDate date = LocalDate.now().plusWeeks(2).with(TemporalAdjusters.nextOrSame(java.time.DayOfWeek.TUESDAY));
        ProductOption thirtyMinutes = option((short) 30);
        when(options.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(10L)).thenReturn(List.of(thirtyMinutes));
        when(holidays.existsBySellerIdAndHolidayDateAndActiveTrue(SELLER_ID, date)).thenReturn(false);
        when(recurringHolidays.findBySellerIdAndActiveTrueOrderByDayOfWeekAsc(SELLER_ID)).thenReturn(List.of());
        when(schedules.findBySellerIdAndActiveTrueOrderByDayOfWeekAscStartTimeAsc(SELLER_ID))
                .thenReturn(List.of(WeeklySchedule.create(SELLER_ID, (short) 2, LocalTime.of(10, 0), LocalTime.of(11, 0), false)));
        Reservation expired = mock(Reservation.class);
        when(expired.getStatus()).thenReturn("결제대기");
        when(expired.isPaymentExpired(org.mockito.ArgumentMatchers.any())).thenReturn(true);
        when(reservations.findBySellerIdAndReservedDateBetweenOrderByReservedDateAscReservedTimeAsc(
                SELLER_ID, date.minusDays(1), date.plusDays(1))).thenReturn(List.of(expired));

        assertThat(service.slots(SELLER_ID, date, (short) 30))
                .extracting(AvailabilityService.SlotCandidate::available)
                .containsOnly(true);
    }

    private ProductOption option(short duration) {
        ProductOption option = mock(ProductOption.class);
        when(option.getDurationMin()).thenReturn(duration);
        return option;
    }
}
