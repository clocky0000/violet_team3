import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/widgets/payment_notice_sheet.dart';

void main() {
  for (final action in ['취소', '계속 결제하기', '바깥 영역']) {
    testWidgets('payment notice returns consent only for continue: $action', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      bool? consent;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  consent = await showPaymentNoticeSheet(context);
                },
                child: const Text('결제하기'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('결제하기'));
      await tester.pumpAndSettle();
      expect(find.text('결제 전 확인해주세요'), findsOneWidget);
      expect(find.text('최초 1회'), findsOneWidget);
      expect(consent, isNull);
      expect(tester.takeException(), isNull);

      if (action == '바깥 영역') {
        await tester.tapAt(const Offset(10, 10));
      } else {
        await tester.tap(find.text(action));
      }
      await tester.pumpAndSettle();
      expect(consent, action == '계속 결제하기');
      expect(find.byType(PaymentNoticeSheet), findsNothing);
    });
  }
}
