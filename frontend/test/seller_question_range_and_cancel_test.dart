import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sellune/core/api/api_client.dart';
import 'package:sellune/features/seller/seller_api.dart';
import 'package:sellune/features/seller/cancel_request_detail/seller_cancel_request_detail_api.dart';
import 'package:sellune/features/seller/cancel_request_detail/seller_cancel_request_detail_components.dart';

http.Response response(Object value) => http.Response(
  jsonEncode(value),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(
    () => SharedPreferences.setMockInitialValues({'sellerAccessToken': 'test'}),
  );
  for (final range in [(20, 20), (17, 23)]) {
    test(
      'question range is inclusive ${range.$1} through ${range.$2}',
      () async {
        final api = SellerApi(
          client: ApiClient(
            httpClient: MockClient((request) async {
              if (request.url.path.endsWith('/questions')) {
                expect(request.url.queryParameters, {
                  'from': '2026-09-${range.$1}',
                  'to': '2026-09-${range.$2}',
                });
                return response([]);
              }
              return response([
                for (final day in [16, 17, 20, 23, 24])
                  {
                    'reservationId': day,
                    'changeRequestId': 100 + day,
                    'productType': '질문제',
                    'status': 'PENDING',
                    'reservedDate': '2026-09-$day',
                    'customerName': 'test',
                    'questionCount': 1,
                  },
              ]);
            }),
          ),
        );
        final result = await api.fetchQuestionApplications(
          fromDate: DateTime(2026, 9, range.$1),
          toDate: DateTime(2026, 9, range.$2),
        );
        expect(
          result.map((r) => r.reservationId),
          range.$1 == 20 ? [20] : [17, 20, 23],
        );
      },
    );
  }
  for (final approve in [true, false]) {
    test(
      'cancellation decision uses change request ID and Korean values: $approve',
      () async {
        final api = SellerCancelRequestDetailApi(
          client: ApiClient(
            httpClient: MockClient((request) async {
              expect(request.method, 'POST');
              expect(
                request.url.path,
                '/api/seller/me/change-requests/42/decision',
              );
              expect(jsonDecode(request.body), {
                'decision': approve ? '승인' : '거절',
                'reason': approve ? '취소 승인' : '취소 거절',
              });
              return response({'reservationId': 7});
            }),
          ),
        );
        await api.decideCancellation(42, approve: approve);
      },
    );
  }
  testWidgets('approval and confirmation buttons receive taps', (tester) async {
    var opening = false;
    var confirmed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SellerCancelRequestDecisionBar(
                    onReject: () {},
                    onApprove: () => setState(() => opening = true),
                  ),
                ),
                if (opening)
                  SellerCancelRequestWarningSheet(
                    action: SellerCancelRequestAction.approve,
                    onClose: () => setState(() => opening = false),
                    onConfirm: () => confirmed++,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('취소 승인'));
    await tester.pump();
    expect(find.text('예약 취소 요청을 승인하시겠어요?'), findsOneWidget);
    await tester.tap(find.text('취소 승인').last);
    expect(confirmed, 1);
  });
}
