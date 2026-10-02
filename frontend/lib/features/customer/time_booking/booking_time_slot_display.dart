import '../../../core/scheduling/booking_time_interval.dart';
import 'time_booking_api.dart';

List<BookingTimeSlot> bookingTimeSlotDisplay(
  List<BookingTimeSlot> source,
  Iterable<int> durations,
) {
  final byMinute = <int, BookingTimeSlot>{};
  for (final slot in source) {
    final minute = clockMinutes(slot.label);
    if (minute != null) byMinute[minute] = slot;
  }
  if (byMinute.isEmpty) return const [];
  final sorted = byMinute.keys.toList()..sort();
  final interval = bookingTimeInterval(durations);
  final start = ((sorted.first + interval - 1) ~/ interval) * interval;
  return [
    for (var minute = start; minute <= sorted.last; minute += interval)
      BookingTimeSlot(
        label:
            '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}',
        available: byMinute[minute]?.available ?? false,
      ),
  ];
}
