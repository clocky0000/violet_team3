import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/customer/payment/payment_verification_code.dart';

void main() {
  for (final code in ['000000', '123456', '987654']) {
    testWidgets('accepts arbitrary six digits $code only once', (tester) async {
      var verified = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 335,
              child: PaymentVerificationCode(onVerified: () => verified++),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), code.substring(0, 5));
      expect(verified, 0);
      await tester.enterText(find.byType(TextField), code);
      await tester.pump(const Duration(milliseconds: 999));
      expect(verified, 0);
      expect(find.byKey(const Key('verification-processing')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(verified, 1);
      await tester.enterText(find.byType(TextField), '111111');
      expect(verified, 1);
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets('resend clears code and restarts countdown', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 335,
            child: PaymentVerificationCode(onVerified: () {}),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('02:56'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123');
    await tester.tap(find.text('재전송'));
    await tester.pump();
    expect(find.text('03:00'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });
}
