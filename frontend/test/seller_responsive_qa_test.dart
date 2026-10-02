import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/features/seller/seller_components.dart';
import 'package:sellune/features/seller/seller_api.dart';
import 'package:sellune/features/seller/product_management/seller_product_management_components.dart';
import 'package:sellune/features/seller/profile_settings/seller_profile_settings_components.dart';
import 'package:sellune/features/seller/profile_settings/seller_profile_settings_api.dart';
import 'package:sellune/core/widgets/app_button.dart';
import 'package:sellune/core/widgets/profile_input.dart';
import 'package:sellune/core/widgets/time_table_card.dart';

void main() {
  for (final width in [320.0, 375.0, 430.0, 768.0]) {
    testWidgets(
      'seller calendar, profile, day timeline and footer fit $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SellerScheduleCalendar(
                  days: List.generate(
                    7,
                    (i) => SellerScheduleDay(
                      weekday: ['월', '화', '수', '목', '금', '토', '일'][i],
                      day: i + 1,
                      month: 9,
                    ),
                  ),
                  selectedDayIndex: 0,
                  viewType: SellerScheduleViewType.day,
                  dropdownOpen: false,
                  weekHighlight: false,
                  onViewTypeTap: () {},
                  onViewTypeChanged: (_) {},
                  onDayTap: (_) {},
                ),
              ),
            ),
          ),
        );
        final first = tester.getRect(find.text('1')),
            last = tester.getRect(find.text('7'));
        expect(first.left, greaterThanOrEqualTo(20));
        expect(last.right, lessThanOrEqualTo(width - 20));
        for (var i = 1; i < 7; i++) {
          expect(
            tester.getCenter(find.text('${i + 1}')).dx -
                tester.getCenter(find.text('$i')).dx,
            closeTo((width - 40) / 7, 0.01),
          );
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  SellerProductBottomActionBar(label: '등록하기', onPressed: () {}),
                ],
              ),
            ),
          ),
        );
        expect(
          tester
              .getRect(find.byKey(const Key('seller-product-action-surface')))
              .width,
          width,
        );
        expect(tester.getRect(find.byType(AppButton)).left, 20);
        expect(tester.getRect(find.byType(AppButton)).right, width - 20);
        final controllers = List.generate(4, (_) => TextEditingController());
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SellerProfileSettingsContent(
                data: const SellerProfileSettingsData(
                  profileImagePath: 'assets/images/default_profile.png',
                  namePlaceholder: '이름',
                  introPlaceholder: '소개',
                  summaryFirstPlaceholder: '요약1',
                  summarySecondPlaceholder: '요약2',
                ),
                nameController: controllers[0],
                introController: controllers[1],
                summaryFirstController: controllers[2],
                summarySecondController: controllers[3],
                canSave: true,
                onBack: () {},
                onChanged: (_) {},
                onImageEditTap: () {},
                onSaveTap: () {},
              ),
            ),
          ),
        );
        expect(
          tester.getSize(find.byType(ProfileInput).first).width,
          width - 40,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Center(
                  child: SellerDayTimeTable(
                    selectedDayIndex: 1,
                    onBookingTap: (_) {},
                    bookings: const [
                      SellerScheduleBooking(
                        customerName: '테스트',
                        method: '전화',
                        durationMinutes: 30,
                        status: 'waiting',
                        startSlot: 0,
                        startMinute: 600,
                        dayIndex: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.getSize(find.byType(TimeTableCard)).width, width - 89);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        for (final c in controllers) {
          c.dispose();
        }
      },
    );
  }
}
