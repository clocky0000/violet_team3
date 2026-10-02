import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/customer/question_booking/question_booking_api.dart';
import 'package:sellune/features/customer/question_booking/question_booking_components.dart';
import 'package:sellune/features/customer/payment/payment_identity_form.dart';

void main() {
  for (final width in [320.0, 375.0, 430.0, 768.0]) {
    testWidgets('customer calendar and identity fit $width', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(
        child: QuestionScheduleContent(
          dates: List.generate(7, (i) => QuestionBookingDateOption(
            weekday: '월', day: '${i + 1}', date: DateTime(2026, 10, i + 1), available: true,
          )), selectedDateIndex: 0, onDateTap: (_) {},
        ),
      ))));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(QuestionScheduleContent)).width, width);
      await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20), child: PaymentIdentityForm(),
      ))));
      await tester.enterText(find.byKey(const Key('identity-name')), '홍길동');
      await tester.pump();
      await tester.enterText(find.byKey(const Key('identity-birth')), '000101');
      await tester.enterText(find.byKey(const Key('identity-digit')), '3');
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(PaymentIdentityForm)).width, width - 40);
    });
  }
}
