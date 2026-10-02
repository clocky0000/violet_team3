import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sellune/core/api/api_client.dart';
import 'package:sellune/features/customer/customer_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sellune/core/widgets/booking_inquiry_overlay.dart';

void main() {
  testWidgets(
    'inquiry opens sample channels and dismisses without blocking closed UI',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                Positioned(
                  top: 100,
                  left: 20,
                  child: TextButton(
                    onPressed: () => taps++,
                    child: const Text('다음'),
                  ),
                ),
                Positioned.fill(
                  child: BookingInquiryOverlay(
                    bottom: 100,
                    api: CustomerApi(
                      client: ApiClient(
                        httpClient: MockClient(
                          (r) async => http.Response(
                            jsonEncode({
                              'channels': [
                                {
                                  'label': '인스타그램 @Starlight_Tarot',
                                  'type': '인스타그램',
                                  'url': 'https://example.com',
                                  'representative': true,
                                },
                                {
                                  'label': '별빛타로 카카오채널',
                                  'type': '카카오채널',
                                  'url': 'https://example.com',
                                  'representative': true,
                                },
                                {
                                  'label': '일반채널',
                                  'type': '인스타그램',
                                  'url': 'https://example.com',
                                  'representative': false,
                                },
                              ],
                            }),
                            200,
                            headers: {
                              'content-type': 'application/json; charset=utf-8',
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('다음'));
      expect(taps, 1);
      await tester.tap(find.byKey(const Key('booking-inquiry-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('인스타그램 @Starlight_Tarot'), findsOneWidget);
      expect(find.text('별빛타로 카카오채널'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(20, 300));
      await tester.pumpAndSettle();
      expect(find.text('별빛타로 카카오채널'), findsNothing);
      await tester.tap(find.byKey(const Key('booking-inquiry-toggle')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('booking-inquiry-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('문의하기'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BookingInquiryOverlay),
          matching: find.byType(ModalBarrier),
        ),
        findsNothing,
      );
    },
  );
}
