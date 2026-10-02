import 'package:sellune/features/customer/question_booking/question_booking_api.dart';
import 'package:sellune/features/customer/question_booking/question_booking_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/customer/time_booking/time_booking_api.dart';
import 'package:sellune/features/customer/time_booking/time_booking_components.dart';

void main() {
  testWidgets(
    'question calendar keeps seven dates and ignores unavailable taps',
    (tester) async {
      int? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: QuestionScheduleContent(
                dates: List.generate(
                  7,
                  (i) => QuestionBookingDateOption(
                    weekday: '월',
                    day: '${i + 1}',
                    date: DateTime(2026, 10, i + 1),
                    available: i == 6,
                  ),
                ),
                selectedDateIndex: -1,
                onDateTap: (i) => tapped = i,
              ),
            ),
          ),
        ),
      );
      for (var i = 1; i <= 7; i++) {
        expect(find.text('$i'), findsOneWidget);
      }
      expect(find.text('날짜를 선택해주세요'), findsOneWidget);
      await tester.tap(find.text('1'));
      expect(tapped, isNull);
      await tester.tap(find.text('7'));
      expect(tapped, 6);
    },
  );

  for (final (duration, start, expected) in [
    (15, '21:15', '21시 15분 - 21시 30분'),
    (30, '21:45', '21시 45분 - 22시 15분'),
    (30, '23:45', '23시 45분 - 다음 날 0시 15분'),
  ]) {
    testWidgets('schedule shows $expected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BookingScheduleContent(
                dates: [
                  BookingDateOption(
                    weekday: '오늘',
                    day: '11',
                    date: DateTime(2026, 9, 11),
                  ),
                ],
                selectedDateIndex: 0,
                timeSlots: [BookingTimeSlot(label: start, available: true)],
                selectedTimeIndex: 0,
                durationMinutes: duration,
                onDateTap: (_) {},
                onTimeTap: (_) {},
              ),
            ),
          ),
        ),
      );
      expect(find.text('예약 가능한 시작 시간'), findsOneWidget);
      expect(find.text('9월 11일 금요일'), findsOneWidget);
      expect(find.text(expected), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
