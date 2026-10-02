import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/widgets/app_checkbox.dart';
import 'package:sellune/features/seller/channel_settings/seller_channel_settings_api.dart';
import 'package:sellune/features/seller/channel_settings/seller_channel_settings_components.dart';

void main() {
  for (final (selected, enabled, expected) in [
    (false, true, AppCheckBoxState.normal),
    (false, false, AppCheckBoxState.disabled),
    (true, false, AppCheckBoxState.selected),
  ]) {
    testWidgets('representative checkbox $expected', (tester) async {
      final name = TextEditingController();
      final url = TextEditingController();
      addTearDown(name.dispose);
      addTearDown(url.dispose);
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: 375,
                  child: SellerChannelBottomSheet(
                    dropdownOpen: false,
                    selectedType: SellerChannelType.kakao,
                    displayNameController: name,
                    urlController: url,
                    canSubmit: true,
                    editing: true,
                    representative: selected,
                    representativeEnabled: enabled,
                    onRepresentativeTap: () => taps++,
                    onDropdownTap: () {},
                    onTypeChanged: (_) {},
                    onInputChanged: (_) {},
                    onCancel: () {},
                    onSubmit: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final checkbox = find.byType(AppCheckBox);
      expect(tester.widget<AppCheckBox>(checkbox).state, expected);
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);
      expect(taps, selected || enabled ? 1 : 0);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('representative channel shows badge', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SellerChannelCard(
            channel: const SellerChannel(
              type: SellerChannelType.kakao,
              displayName: '채널',
              url: 'https://example.com',
              isRepresentative: true,
            ),
            onEditTap: () {},
            onDeleteTap: () {},
          ),
        ),
      ),
    );
    expect(find.text('대표'), findsOneWidget);
  });
}
