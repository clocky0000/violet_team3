import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/customer/payment/payment_identity_form.dart';

void main() {
  testWidgets(
    'identity fields reveal progressively and request requires all values',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(width: 335, child: PaymentIdentityForm()),
          ),
        ),
      );
      expect(find.byKey(const Key('identity-birth')), findsNothing);
      await tester.enterText(find.byKey(const Key('identity-name')), '홍길동');
      await tester.pump();
      expect(find.byKey(const Key('identity-birth')), findsOneWidget);
      expect(find.byKey(const Key('identity-phone')), findsNothing);
      await tester.enterText(find.byKey(const Key('identity-birth')), '000101');
      await tester.enterText(find.byKey(const Key('identity-digit')), '3');
      await tester.pump();
      expect(find.byKey(const Key('identity-phone')), findsOneWidget);
      expect(
        tester.widget<TextButton>(find.byType(TextButton)).onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('identity-carrier')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('LG U+').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('identity-phone')),
        '01012345678',
      );
      await tester.pump();
      expect(
        tester.widget<TextButton>(find.byType(TextButton)).onPressed,
        isNotNull,
      );
      await tester.enterText(find.byKey(const Key('identity-name')), '');
      await tester.pump();
      expect(
        tester.widget<TextButton>(find.byType(TextButton)).onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
