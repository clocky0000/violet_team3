import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/router.dart';
import 'package:sellune/core/widgets/app_logo.dart';
import 'package:sellune/features/seller/login/seller_login_components.dart';
import 'package:sellune/features/seller/login/seller_login_screen.dart';

void main() {
  testWidgets('three quick taps cannot bypass login', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const SellerLoginScreen(),
        routes: {AppRoutes.sellerDashboard: (_) => const Text('dashboard')},
      ),
    );
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(AppLogo));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expect(find.byType(SellerLoginScreen), findsOneWidget);
    expect(find.text('dashboard'), findsNothing);
  });

  testWidgets('password done submits the same callback as the login button', (
    tester,
  ) async {
    final phone = TextEditingController();
    final password = TextEditingController();
    addTearDown(phone.dispose);
    addTearDown(password.dispose);
    var submissions = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SellerLoginContent(
            autoLogin: false,
            phoneController: phone,
            passwordController: password,
            onAutoLoginTap: () {},
            onLoginTap: () => submissions++,
            onFindPasswordTap: () {},
            onSignUpTap: () {},
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField).first, '01012345678');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    expect(submissions, 0);
    await tester.enterText(find.byType(TextField).last, 'sample-password');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submissions, 1);
    await tester.tap(find.text('로그인'));
    expect(submissions, 2);
  });
}
