import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/router.dart';
import 'package:sellune/features/seller/login/seller_login_components.dart';

void main() {
  test(
    'seller routes have no forward or reverse transition and preserve arguments',
    () {
      final arguments = Object();
      for (final name in AppRoutes.routes.keys.where(
        (name) => name.startsWith('/seller'),
      )) {
        final settings = RouteSettings(name: name, arguments: arguments);
        final route = AppRoutes.generateRoute(settings)! as PageRoute;
        expect(route.transitionDuration, Duration.zero);
        expect(route.reverseTransitionDuration, Duration.zero);
        expect(identical(route.settings.arguments, arguments), isTrue);
        route.dispose();
      }
      final customer =
          AppRoutes.generateRoute(
                const RouteSettings(name: AppRoutes.customer),
              )!
              as PageRoute;
      expect(customer, isA<MaterialPageRoute>());
      customer.dispose();
    },
  );
  testWidgets('seller login formats digits and preserves password input', (
    tester,
  ) async {
    final phone = TextEditingController(), password = TextEditingController();
    addTearDown(phone.dispose);
    addTearDown(password.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SellerLoginInput(
                label: '전화번호',
                hintText: '010-0000-0000',
                controller: phone,
                keyboardType: TextInputType.phone,
              ),
              SellerLoginInput(
                label: '비밀번호',
                hintText: '비밀번호',
                controller: password,
                obscureText: true,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField).first, '01012345678');
    expect(phone.text, '010-1234-5678');
    await tester.enterText(find.byType(TextField).first, '010-9876-5432');
    expect(phone.text, '010-9876-5432');
    await tester.enterText(find.byType(TextField).last, 'ab-12!');
    expect(password.text, 'ab-12!');
  });
}
