import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/customer/payment/payment_flow_screen.dart';

void main() {
  testWidgets(
    'registered account loads, verifies and completes without registration',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: PaymentFlowScreen(
            hasRegisteredAccount: true,
            reservation: {
              'price': '22,000원',
              'notifyPhone': '010-1234-9876',
              'sellerName': '별빛타로',
            },
          ),
        ),
      );
      expect(find.text('본인 확인'), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('본인 확인'), findsOneWidget);
      expect(find.text('약관동의'), findsNothing);
      expect(find.text('22,000원'), findsOneWidget);
      expect(find.textContaining('010-****-9876로'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('payment-verification-code')),
        '000000',
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('비밀번호 입력'), findsOneWidget);
      expect(find.text('별빛타로'), findsOneWidget);
      for (final key in [
        '1',
        'delete',
        '2',
        'clear',
        '1',
        '2',
        '3',
        '4',
        '5',
      ]) {
        await tester.tap(find.byKey(ValueKey('payment-pin-key-$key')));
        await tester.pump();
      }
      expect(find.text('결제가 완료되었어요!'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('payment-pin-key-6')));
      await tester.pump();
      expect(find.text('결제가 완료되었어요!'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'dismiss verification and change account preserves first registration flow',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: PaymentFlowScreen(
            hasRegisteredAccount: true,
            reservation: {'price': '12,000원'},
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.text('변경'));
      await tester.pumpAndSettle();
      expect(find.text('약관동의'), findsOneWidget);
      expect(find.text('본인 인증'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
