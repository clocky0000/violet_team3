import 'package:sellune/features/customer/reservation_detail/reservation_detail_components.dart';
import 'package:sellune/features/customer/reservation_detail/reservation_detail_api.dart';
import 'package:sellune/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/widgets/booking_progress_bar.dart';
import 'package:sellune/core/widgets/nav_bar_top.dart';
import 'package:sellune/core/widgets/type_list_card.dart';
import 'package:sellune/features/customer/time_booking/time_booking_api.dart';
import 'package:sellune/features/customer/time_booking/time_booking_components.dart';
import 'package:sellune/features/seller/application_detail/seller_application_detail_components.dart';
import 'package:sellune/features/seller/application_detail/seller_application_detail_screen.dart';
import 'package:sellune/features/seller/cancel_request_detail/seller_cancel_request_detail_components.dart';

void main() {
  for (final width in [320.0, 375.0, 430.0, 768.0]) {
    testWidgets('booking and confirmation surfaces fill $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const NavBarTop(),
                const BookingProgressBar(currentStep: 2),
                TimeBookingContent(
                  options: const [
                    TimeBookingOption(
                      title: '30분 상담',
                      price: '30,000원',
                      description: '상담',
                    ),
                  ],
                  selectedIndex: 0,
                  onOptionTap: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(NavBarTop)).width, width);
      expect(tester.getSize(find.byType(BookingProgressBar)).width, width);
      expect(tester.getRect(find.byType(TypeListCard)).left, 20);
      expect(tester.getRect(find.byType(TypeListCard)).right, width - 20);
      expect(
        tester.getSize(find.byType(FractionallySizedBox)).width,
        width / 2,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ReservationStepProgress(
              status: ReservationDetailStatus.pendingApproval,
            ),
          ),
        ),
      );
      final progress = find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.color == AppColors.primary500 &&
            w.constraints?.maxHeight == 2,
      );
      expect(tester.getRect(progress).left, 33);
      expect(tester.getRect(progress).right, width / 2);
      for (final sheet in <Widget>[
        SellerApplicationWarningSheet(
          action: SellerApplicationDecisionAction.approve,
          onClose: () {},
          onConfirm: () {},
        ),
        SellerApplicationRejectionSheet(onClose: () {}, onConfirm: (_, _) {}),
        SellerApplicationApprovalCompleteSheet(onConfirm: () {}),
        SellerApplicationApprovalCompleteSheet(
          rejected: true,
          onConfirm: () {},
        ),
      ]) {
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: sheet)));
        await tester.pumpAndSettle();
        final panels = find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).borderRadius ==
                  const BorderRadius.vertical(top: Radius.circular(12)),
        );
        expect(panels, findsOneWidget);
        expect(tester.getRect(panels).left, 0);
        expect(tester.getRect(panels).right, width);
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(
        const MaterialApp(home: SellerApplicationDetailScreen()),
      );
      await tester.pumpAndSettle();
      tester
          .widget<SellerApplicationDecisionBar>(
            find.byType(SellerApplicationDecisionBar),
          )
          .onApprove();
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(SellerApplicationWarningSheet)).width,
        width,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SellerCancelRequestDecisionBar(
              onReject: () {},
              onApprove: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
