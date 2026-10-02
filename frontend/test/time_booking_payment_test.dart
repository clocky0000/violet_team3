import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sellune/core/api/api_client.dart';
import 'package:sellune/core/widgets/payment_notice_sheet.dart';
import 'package:sellune/core/widgets/booking_inquiry_overlay.dart';
import 'package:sellune/features/customer/payment/payment_flow_screen.dart';
import 'package:sellune/features/customer/time_booking/time_booking_api.dart';
import 'package:sellune/features/customer/time_booking/time_booking_components.dart';
import 'package:sellune/features/customer/time_booking/time_booking_screen.dart';

void main() {
  for (final mode in ['normal', 'product', 'back', 'date']) {
    testWidgets('time payment preserves a valid selected slot ($mode)', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(430, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Map<String, dynamic>? submitted;
      final api = TimeBookingApi(
        client: ApiClient(
          httpClient: MockClient((r) async {
            Object body;
            if (r.method == 'POST') {
              submitted = jsonDecode(r.body) as Map<String, dynamic>;
              body = {
                'reservationId': 101,
                'orderCode': 'test-order',
                'accessToken': 'test-token',
                'estimatedAmount': 30000,
              };
            } else if (r.url.path.endsWith('/page')) {
              body = {
                'displayName': '별빛타로',
                'products': [
                  {
                    'id': 1,
                    'type': '시간제',
                    'options': [
                      {'id': 11, 'durationMin': 15, 'unitPrice': 15000},
                      {'id': 12, 'durationMin': 30, 'unitPrice': 30000},
                    ],
                  },
                ],
              };
            } else {
              body = [
                {'time': '10:50', 'available': true},
              ];
            }
            return http.Response(
              jsonEncode(body),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }),
        ),
      );
      await tester.pumpWidget(MaterialApp(home: TimeBookingScreen(api: api)));
      await tester.pumpAndSettle();
      T widget<T extends Widget>() => tester.widget<T>(find.byType(T));
      widget<TimeBookingContent>().onOptionTap(0);
      await tester.pumpAndSettle();
      widget<TimeBookingBottomBar>().onNext!();
      await tester.pumpAndSettle();
      widget<BookingScheduleContent>().onTimeTap(0);
      await tester.pumpAndSettle();
      widget<TimeBookingBottomBar>().onNext!();
      await tester.pumpAndSettle();
      final scroll = tester.widget<SingleChildScrollView>(
        find.byKey(TimeBookingScreen.scrollViewKey),
      );
      expect(
        tester.getSize(find.byKey(TimeBookingScreen.scrollViewKey)).height,
        1000,
      );
      scroll.controller!.jumpTo(scroll.controller!.position.maxScrollExtent);
      await tester.pump();
      final buttonTop = 1000 - widget<BookingInquiryOverlay>().bottom - 44;
      expect(
        buttonTop - tester.getRect(find.byType(BookingInfoInputContent)).bottom,
        closeTo(20, 0.01),
      );
      final info = widget<BookingInfoInputContent>();
      info.customerNameController!.text = '테스트';
      info.contactValueController!.text = '010-2222-4444';
      info.notifyPhoneController!.text = '010-2222-4444';
      info.onNoticeAgreeTap();
      info.onPrivacyAgreeTap();
      await tester.pumpAndSettle();
      widget<BookingInfoInputContent>().onSubmit!();
      await tester.pumpAndSettle();
      expect(find.byType(BookingPaymentContent), findsOneWidget);
      if (mode != 'normal') {
        if (mode == 'date') {
          widget<BookingPaymentContent>().onScheduleChange();
          await tester.pumpAndSettle();
          widget<BookingScheduleContent>().onDateTap(1);
          await tester.pumpAndSettle();
          widget<TimeBookingHeader>().onBack();
        } else {
          widget<BookingPaymentContent>().onProductChange();
          await tester.pumpAndSettle();
          widget<TimeBookingContent>().onOptionTap(1);
          await tester.pumpAndSettle();
          if (mode == 'back') {
            widget<TimeBookingHeader>().onBack();
          } else {
            widget<TimeBookingBottomBar>().onNext!();
          }
          await tester.pumpAndSettle();
        }
        await tester.pumpAndSettle();
        expect(find.byType(BookingScheduleContent), findsOneWidget);
        expect(widget<TimeBookingBottomBar>().enabled, isFalse);
        expect(submitted, isNull);
        widget<BookingScheduleContent>().onTimeTap(0);
        await tester.pumpAndSettle();
        widget<TimeBookingBottomBar>().onNext!();
        await tester.pumpAndSettle();
      }
      widget<PaymentBottomBar>().onPaymentTap();
      await tester.pumpAndSettle();
      final sheet = tester.element(find.byType(PaymentNoticeSheet));
      Navigator.of(sheet).pop(true);
      await tester.pumpAndSettle();
      expect(find.byType(PaymentFlowScreen), findsOneWidget);
      expect(widget<PaymentFlowScreen>().reservation['sellerName'], '별빛타로');
      expect(
        submitted?['productOptionId'],
        mode == 'normal' || mode == 'date' ? 11 : 12,
      );
      expect(submitted?['reservedTime'], '10:50');
      expect(
        submitted?['durationMin'],
        mode == 'normal' || mode == 'date' ? 15 : 30,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  }
}
