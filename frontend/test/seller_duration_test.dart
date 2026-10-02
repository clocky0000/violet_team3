import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/widgets/app_button.dart';
import 'package:sellune/core/widgets/quantity_button.dart';
import 'package:sellune/features/seller/product_management/seller_duration_sheet.dart';

void main() {
  testWidgets(
    'duration defaults to 15, steps by five, validates minimum and duplicates',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SellerDurationSheet(existingMinutes: {30})),
        ),
      );
      final field = find.byKey(const Key('duration-input'));
      expect(tester.widget<TextField>(field).controller!.text, '15');
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const Key('duration-minus')));
        await tester.pump();
      }
      expect(tester.widget<TextField>(field).controller!.text, '5');
      expect(
        tester
            .widget<QuantityButton>(find.byKey(const Key('duration-minus')))
            .state,
        QuantityButtonState.disabled,
      );
      await tester.tap(find.byKey(const Key('duration-plus')));
      await tester.pump();
      expect(tester.widget<TextField>(field).controller!.text, '10');
      for (final value in ['', '4', '7', '16', '30']) {
        await tester.enterText(field, value);
        await tester.pump();
        expect(
          tester.widget<AppButton>(find.widgetWithText(AppButton, '완료')).state,
          AppButtonState.disabled,
        );
      }
      await tester.enterText(field, '25');
      await tester.pump();
      expect(
        tester.widget<AppButton>(find.widgetWithText(AppButton, '완료')).state,
        AppButtonState.normal,
      );
    },
  );
}
