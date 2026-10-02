import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/customer/payment/payment_flow_screen.dart';

void main() {
  testWidgets(
    'loading switches to identity and terms after exactly one second',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: PaymentFlowScreen(reservation: {'price': '15,000원'}),
        ),
      );
      expect(find.text('결제 계좌'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 999));
      expect(find.text('약관동의'), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text('본인 인증'), findsOneWidget);
      expect(find.text('약관동의'), findsOneWidget);
      expect(find.text('결제 계좌'), findsNothing);
      for (var index = 0; index < 2; index++) {
        await tester.tap(find.text('[필수] 서비스 이용약관 동의').at(index));
        await tester.pumpAndSettle();
        expect(find.text('서비스 이용약관 동의'), findsOneWidget);
        expect(find.text('나중에 추가 예정'), findsOneWidget);
        await tester.tap(find.text('확인'));
        await tester.pumpAndSettle();
        expect(find.text('나중에 추가 예정'), findsNothing);
        expect(find.text('약관동의'), findsOneWidget);
      }
      await tester.tap(find.text('필수항목 모두 동의'));
      await tester.pump();
      await tester.tap(find.text('동의하고 계속하기'));
      await tester.pump();
      expect(find.text('약관동의'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('leaving loading cancels timer', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: PaymentFlowScreen(reservation: {})),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });
}
