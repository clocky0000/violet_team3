package com.violet.backend.seller;

import com.violet.backend.seller.domain.Holiday;
import com.violet.backend.seller.domain.RecurringHoliday;
import com.violet.backend.seller.domain.WeeklySchedule;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.util.List;

public final class AvailabilityDtos {
    private AvailabilityDtos() {}

    public record SettingsResponse(
            List<WeeklySchedule> weeklySchedules,
            List<RecurringHoliday> recurringHolidays,
            List<Holiday> holidays,
            int slotIntervalMin
    ) {}

    public record SlotIntervalResponse(int slotIntervalMin) {}

    public record RegularHolidaysBulkRequest(
            @NotNull @Size(max = 7) List<@Min(1) @Max(7) Integer> daysOfWeek
    ) {}
}
