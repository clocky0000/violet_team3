import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/seller/available_time_settings/seller_available_time_settings_api.dart';
import 'package:sellune/features/seller/available_time_settings/seller_available_time_settings_components.dart';

void main() {
  testWidgets('groups equal open-day times and expands unequal times', (
    tester,
  ) async {
    const closed = {SellerClosedDay.monday, SellerClosedDay.friday};
    final slots = {
      for (final day in SellerClosedDay.values)
        day: [
          const SellerReservationTimeSlot(startMinute: 1200, endMinute: 1500),
        ],
    };
    Future<void> render() => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SellerReservationTimeSummary(
            closedDays: closed,
            slotsByDay: Map.of(slots),
          ),
        ),
      ),
    );
    await render();
    expect(find.text('휴무일 제외 모든 요일'), findsOneWidget);
    expect(find.text('20:00 ~ 다음날 01:00'), findsOneWidget);
    slots[SellerClosedDay.thursday] = [
      const SellerReservationTimeSlot(startMinute: 1260, endMinute: 1560),
    ];
    await render();
    expect(find.text('휴무일 제외 모든 요일'), findsNothing);
    expect(find.text('월요일'), findsNothing);
    expect(find.text('금요일'), findsNothing);
    expect(find.text('목요일'), findsOneWidget);
    expect(find.text('21:00 ~ 다음날 02:00'), findsOneWidget);
    expect(find.text('20:00 ~ 다음날 01:00'), findsNWidgets(4));
    slots.clear();
    await render();
    expect(find.text('휴무일 제외 모든 요일'), findsNothing);
    expect(find.text('목요일'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
