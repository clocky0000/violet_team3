import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/customer/payment/payment_account_screen.dart';

void main() {
  testWidgets(
    'account prototype preserves details through edit and completion',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      bool? completed;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  completed = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => const PaymentAccountScreen(
                        name: '김테스트',
                        birth: '010203',
                        reservation: {
                          'price': '30,000원',
                          'date': '2026.09.12',
                          'time': '14:00 ~ 14:30',
                        },
                      ),
                    ),
                  );
                },
                child: const Text('시작'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('시작'));
      await tester.pumpAndSettle();
      expect(find.text('김테스트(010203)님 명의의 계좌만 등록할 수 있어요.'), findsOneWidget);
      TextButton button(String label) =>
          tester.widget<TextButton>(find.widgetWithText(TextButton, label));
      expect(button('등록').onPressed, isNull);
      await tester.enterText(
        find.byKey(const ValueKey('payment-account-number')),
        '3333020337289',
      );
      await tester.pump();
      expect(button('등록').onPressed, isNull);
      await tester.tap(find.text('카카오뱅크'));
      await tester.pump();
      await tester.tap(find.text('등록'));
      await tester.pumpAndSettle();
      expect(button('확인').onPressed, isNull);
      await tester.tap(find.text('수정'));
      await tester.pump();
      expect(find.text('3333020337289'), findsOneWidget);
      await tester.tap(find.text('등록'));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('payment-deposit-code')),
        '00',
      );
      await tester.pump();
      expect(button('확인').onPressed, isNull);
      await tester.enterText(
        find.byKey(const ValueKey('payment-deposit-code')),
        '000',
      );
      await tester.pump();
      await tester.tap(find.text('확인'));
      await tester.pumpAndSettle();
      expect(find.text('ARS 인증'), findsOneWidget);
      await tester.tap(find.text('인증완료'));
      await tester.pumpAndSettle();
      expect(find.text('자동이체 등록 문자가 가더라도\n놀라지 마세요!'), findsOneWidget);
      await tester.tap(find.text('확인'));
      await tester.pumpAndSettle();
      expect(find.text('30,000원'), findsOneWidget);
      expect(find.text('2026.09.12 14:00 ~ 14:30'), findsOneWidget);
      await tester.tap(find.text('결제하기'));
      await tester.pumpAndSettle();
      expect(find.text('비밀번호 입력'), findsOneWidget);
      expect(completed, isNull);
      for (final digit in '123456'.split('')) {
        await tester.tap(find.byKey(ValueKey('payment-pin-key-$digit')));
        await tester.pump();
      }
      expect(find.text('결제가 완료되었어요!'), findsOneWidget);
      expect(completed, isNull);
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pumpAndSettle();
      expect(completed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
