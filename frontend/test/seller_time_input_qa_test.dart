import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/widgets/dropdown_time_select.dart';
import 'package:sellune/core/widgets/time_select_list.dart';
import 'package:sellune/features/seller/available_time_settings/seller_available_time_settings_api.dart';
import 'package:sellune/features/seller/available_time_settings/seller_available_time_settings_components.dart';
import 'package:sellune/features/seller/product_management/seller_product_management_components.dart';

void main() {
  testWidgets(
    'time menu is anchored and all hours can be scrolled and selected',
    (tester) async {
      tester.view.physicalSize = const Size(375, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      int? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SellerReservationTimeScreenContent(
              sameForAllDays: false,
              closedDays: const {},
              slotsByDay: const {},
              openDropdown: SellerOpenReservationTimeDropdown(
                day: SellerClosedDay.values.first,
                slotIndex: 0,
                field: SellerReservationTimeField.start,
              ),
              onBack: () {},
              onSameForAllChanged: (_) {},
              onDropdownTap: (_, _, _) {},
              onTimeSelected: (value) => selected = value,
              onSave: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      final menu = find.byType(TimeSelectList);
      expect(
        tester.getTopLeft(menu).dy -
            tester.getBottomLeft(find.byType(DropdownTimeSelect).first).dy,
        closeTo(4, .1),
      );
      final list = find.descendant(of: menu, matching: find.byType(Scrollable));
      await tester.scrollUntilVisible(
        find.text('23:00'),
        180,
        scrollable: list,
      );
      await tester.tap(find.text('23:00'));
      expect(selected, 1380);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('last option description stays above keyboard and next button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final prices = List.generate(
      3,
      (_) => TextEditingController(text: '10000'),
    );
    final descriptions = List.generate(3, (_) => TextEditingController());
    addTearDown(() {
      for (final c in [...prices, ...descriptions]) {
        c.dispose();
      }
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SellerTimeProductOptionStep(
            minutes: const [15, 30, 60],
            priceControllers: prices,
            descriptionControllers: descriptions,
            canNext: true,
            optionIndexForMinute: (m) => [15, 30, 60].indexOf(m),
            onBack: () {},
            onChanged: (_) {},
            onNextTap: () {},
          ),
        ),
      ),
    );
    final field = find.byType(TextField).last;
    await tester.ensureVisible(field);
    await tester.tap(field);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    await tester.enterText(field, '60분 상담 설명');
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(field).dy, lessThanOrEqualTo(450));
    expect(descriptions.last.text, '60분 상담 설명');
    expect(tester.takeException(), isNull);
  });
}
