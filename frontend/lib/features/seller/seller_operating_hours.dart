import 'available_time_settings/seller_available_time_settings_api.dart';

/// Calendar-day ranges, including the previous day's overnight opening.
class SellerOperatingHours {
  const SellerOperatingHours(this.weekly, this.holidays);
  final SellerReservationTimeSettings weekly;
  final SellerClosedDaySettings holidays;

  bool _closed(DateTime date) =>
      (holidays.regularEnabled &&
          holidays.regularClosedDays.contains(
            SellerClosedDay.values[date.weekday - 1],
          )) ||
      (holidays.temporaryEnabled &&
          holidays.temporaryClosedDates.any(
            (d) =>
                d.year == date.year &&
                d.month == date.month &&
                d.day == date.day,
          ));

  List<(int, int)> closedRanges(DateTime date) {
    if (_closed(date)) return [(0, 1440)];
    final open = List.filled(1440, false);
    for (final offset in [-1, 0]) {
      final source = DateTime(date.year, date.month, date.day + offset);
      if (_closed(source)) continue;
      for (final slot
          in weekly.slotsByDay[SellerClosedDay.values[source.weekday - 1]] ??
              <SellerReservationTimeSlot>[]) {
        if (slot.startMinute == null || slot.endMinute == null) continue;
        final start = (slot.startMinute! + offset * 1440).clamp(0, 1440);
        final end = (slot.endMinute! + offset * 1440).clamp(0, 1440);
        for (var minute = start; minute < end; minute++) {
          open[minute] = true;
        }
      }
    }
    final ranges = <(int, int)>[];
    int? start;
    for (var minute = 0; minute <= 1440; minute++) {
      if (minute < 1440 && !open[minute]) {
        start ??= minute;
      } else if (start != null) {
        ranges.add((start, minute));
        start = null;
      }
    }
    return ranges;
  }
}
