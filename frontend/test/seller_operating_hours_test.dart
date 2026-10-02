import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/seller/seller_operating_hours.dart';
import 'package:sellune/features/seller/available_time_settings/seller_available_time_settings_api.dart';
import 'package:sellune/features/seller/seller_components.dart';
import 'package:sellune/features/seller/seller_api.dart';
import 'package:sellune/core/widgets/time_table_card.dart';

void main() {
  const holidays = SellerClosedDaySettings(regularEnabled: false, temporaryEnabled: false, regularClosedDays: {}, temporaryClosedDates: []);
  test('weekday and previous overnight windows determine closed ranges', () {
    const hours = SellerOperatingHours(SellerReservationTimeSettings(sameForAllDays: false, slotsByDay: {
      SellerClosedDay.monday: [SellerReservationTimeSlot(startMinute: 1200, endMinute: 1500)],
      SellerClosedDay.tuesday: [SellerReservationTimeSlot(startMinute: 600, endMinute: 720), SellerReservationTimeSlot(startMinute: 1200, endMinute: 1440)],
    }), holidays);
    expect(hours.closedRanges(DateTime(2026, 9, 15)), [(60, 600), (720, 1200)]);
    expect(hours.closedRanges(DateTime(2026, 9, 16)), [(0, 1440)]);
  });
  test('holiday overrides weekly hours', () {
    final hours = SellerOperatingHours(const SellerReservationTimeSettings(sameForAllDays: false, slotsByDay: {
      SellerClosedDay.tuesday: [SellerReservationTimeSlot(startMinute: 0, endMinute: 1440)],
    }), SellerClosedDaySettings(regularEnabled: false, temporaryEnabled: true, regularClosedDays: {}, temporaryClosedDates: [DateTime(2026, 9, 15)]));
    expect(hours.closedRanges(DateTime(2026, 9, 15)), [(0, 1440)]);
  });
  testWidgets('daytime and evening cards use real time positions, no fake closed label', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: SellerDayTimeTable(
      selectedDayIndex: 1, onBookingTap: (_) {}, bookings: [
        for (final minute in [600, 1200]) SellerScheduleBooking(customerName: '$minute', method: '전화', durationMinutes: 30, status: 'waiting', startSlot: 0, startMinute: minute, dayIndex: 1),
      ],
    )))));
    final first = tester.getTopLeft(find.byType(TimeTableCard).at(0)).dy;
    final second = tester.getTopLeft(find.byType(TimeTableCard).at(1)).dy;
    expect(second - first, 2000);
    expect(find.text('01:00 - 20:00'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
