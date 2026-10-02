import 'package:sellune/core/widgets/timetable_geometry.dart';
import 'package:sellune/features/customer/time_booking/time_booking_api.dart';
import 'package:sellune/features/seller/seller_operating_hours.dart';
import 'package:sellune/features/seller/available_time_settings/seller_available_time_settings_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/widgets/time_table_card.dart';
import 'package:sellune/features/seller/seller_components.dart';
import 'package:sellune/features/seller/seller_api.dart';
import 'package:sellune/features/customer/time_booking/time_booking_components.dart';
import 'package:sellune/features/customer/question_booking/question_booking_components.dart';
import 'package:sellune/features/customer/payment/payment_summary.dart';

void main() {
  test('grid includes half-hour labels and off-quarter booking boundaries', () {
    for (final configured in [10, 15, 30, 45, 60]) {
      final interval = TimetableGeometry.gridInterval(configured, [850, 880]);
      for (final minute in [840, 850, 870, 880, 900]) {
        expect(
          minute % interval,
          0,
          reason: '$configured minute setting: $minute',
        );
      }
    }
    expect(TimetableGeometry.gridInterval(15, [45, 60]), 15);
    expect(TimetableGeometry.gridInterval(10, [850, 880]), 10);
  });

  testWidgets('closed band hides grid and centers its label', (tester) async {
    const hours = SellerOperatingHours(
      SellerReservationTimeSettings(sameForAllDays: false, slotsByDay: {}),
      SellerClosedDaySettings(
        regularEnabled: false,
        temporaryEnabled: false,
        regularClosedDays: {},
        temporaryClosedDates: [],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SellerDayTimeTable(
              selectedDayIndex: 1,
              bookings: const [],
              operatingHours: hours,
              onBookingTap: (_) {},
            ),
          ),
        ),
      ),
    );
    final label = find.text('운영 시간 외');
    final range = find.text('00:00 - 24:00');
    final table = tester.getRect(find.byType(SellerDayTimeTable));
    final center =
        (tester.getRect(label).top + tester.getRect(range).bottom) / 2;
    expect(center, closeTo(table.top + 1440 / 30 * 100 / 2, .01));
    final mask = find
        .ancestor(of: label, matching: find.byType(ColoredBox))
        .first;
    expect(tester.widget<ColoredBox>(mask).color, Colors.white);
    expect(tester.getRect(mask).height, 1440 / 30 * 100);
    expect(tester.takeException(), isNull);
  });

  for (final duration in [20, 30, 60]) {
    testWidgets('$duration minute card matches ten minute grid without inset', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SellerDayTimeTable(
                timeInterval: 10,
                selectedDayIndex: 1,
                onBookingTap: (_) {},
                bookings: [
                  SellerScheduleBooking(
                    customerName: '테스트',
                    method: '전화',
                    durationMinutes: duration,
                    status: 'waiting',
                    startSlot: 0,
                    startMinute: 850,
                    dayIndex: 1,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final table = tester.getTopLeft(find.byType(SellerDayTimeTable));
      final card = tester.getRect(find.byType(TimeTableCard));
      expect(card.top - table.dy, closeTo(850 / 30 * 100, .01));
      expect(card.height, closeTo(duration / 10 * (100 / 3), .01));
      expect(card.bottom - table.dy, closeTo((850 + duration) / 30 * 100, .01));
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('type selection and checkout dividers span screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final content in <Widget>[
      TimeBookingContent(
        options: const [],
        selectedIndex: null,
        onOptionTap: (_) {},
      ),
      BookingPaymentContent(
        duration: '30분',
        price: '30,000원',
        date: '9월 20일',
        time: '10:00 ~ 10:30',
        contactMethod: BookingContactMethod.call,
        customerName: '고객',
        contactValue: '010-1111-2222',
        notifyPhone: '010-1111-2222',
        onProductChange: () {},
        onScheduleChange: () {},
        onInfoChange: () {},
      ),
      QuestionPaymentContent(
        questionCount: 3,
        price: '45,000원',
        date: '9월 20일',
        customerName: '고객',
        contactValue: 'id',
        notifyPhone: '010-1111-2222',
        onProductChange: () {},
        onScheduleChange: () {},
        onInfoChange: () {},
      ),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: content)),
        ),
      );
      final dividers = find.byWidgetPredicate(
        (w) => w is SizedBox && w.height == 8 && w.width == double.infinity,
      );
      expect(dividers, findsWidgets);
      for (var i = 0; i < dividers.evaluate().length; i++) {
        expect(tester.getRect(dividers.at(i)).left, 0);
        expect(tester.getSize(dividers.at(i)).width, 430);
      }
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets('payment summary orders seller amount and schedule', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PaymentSummary(
            reservation: {
              'sellerName': '별빛타로',
              'price': '45,000원',
              'date': '9월 20일',
              'time': '10:00 ~ 10:30',
            },
          ),
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('별빛타로')).dy,
      lessThan(tester.getTopLeft(find.text('45,000원')).dy),
    );
    expect(
      tester.getTopLeft(find.text('45,000원')).dy,
      lessThan(tester.getTopLeft(find.text('9월 20일 10:00 ~ 10:30')).dy),
    );
  });
}
