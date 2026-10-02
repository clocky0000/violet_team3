import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/customer/payment/payment_password_screen.dart';

void main() {
  testWidgets(
    'PIN registration, mismatch, deletion and matching confirmation',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: PaymentPasswordScreen()));
      Future<void> enter(String code) async {
        for (final digit in code.split('')) {
          await tester.tap(find.byKey(ValueKey('pin-key-$digit')));
          await tester.pump();
        }
      }

      expect(find.text('비밀번호 등록'), findsOneWidget);
      List<Offset> positions() => [
        for (var digit = 0; digit < 10; digit++)
          tester.getTopLeft(find.byKey(ValueKey('pin-key-$digit'))),
      ];
      final firstPositions = positions();
      await enter('12345');
      expect(positions(), firstPositions);
      await enter('6');
      expect(find.text('비밀번호 확인'), findsOneWidget);
      final confirmationPositions = positions();
      expect(confirmationPositions, isNot(equals(firstPositions)));
      expect(confirmationPositions.toSet(), firstPositions.toSet());
      await enter('000000');
      expect(positions(), confirmationPositions);
      expect(find.text('비밀번호가 일치하지 않아요. 다시 입력해주세요.'), findsOneWidget);
      await enter('9');
      await tester.tap(find.byKey(const ValueKey('pin-key-delete')));
      await tester.pump();
      await enter('123456');
      expect(find.text('비밀번호 등록 완료'), findsOneWidget);
      expect(find.byKey(const ValueKey('pin-key-1')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
