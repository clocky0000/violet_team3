import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/scheduling/booking_time_interval.dart';
import 'package:sellune/core/widgets/time_table_card.dart';
import 'package:sellune/features/customer/time_booking/time_booking_api.dart';
import 'package:sellune/features/customer/time_booking/booking_time_slot_display.dart';

void main() {
  test('all options determine the interval with a minimum of ten', () {
    expect(bookingTimeInterval([15, 30, 60]), 15);
    expect(bookingTimeInterval([20, 30, 60]), 10);
    expect(bookingTimeInterval([15, 30, 50]), 10);
    expect(bookingTimeInterval([5, 15]), 10);
    expect(bookingTimeInterval([45, 90]), 15);
  });
  test('display keeps unavailable slots and never invents availability', () {
    const source = [
      BookingTimeSlot(label: '20:00', available: true),
      BookingTimeSlot(label: '20:15', available: true),
      BookingTimeSlot(label: '20:20', available: false),
      BookingTimeSlot(label: '20:30', available: true),
    ];
    final ten = bookingTimeSlotDisplay(source, [20, 30, 60]);
    expect(ten.map((s) => s.label), ['20:00', '20:10', '20:20', '20:30']);
    expect(ten.map((s) => s.available), [true, false, false, true]);
    final fifteen = bookingTimeSlotDisplay(source, [15, 30, 60]);
    expect(fifteen.map((s) => s.label), ['20:00', '20:15', '20:30']);
    expect(bookingTimeSlotDisplay([], [5]), isEmpty);
  });
  testWidgets('custom duration cards fit their allotted heights', (
    tester,
  ) async {
    for (final minutes in [5, 10, 20, 25, 50]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(child: TimeTableCard(durationMinutes: minutes)),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: '$minutes minute card');
    }
  });
}
