import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sellune/core/api/api_client.dart';
import 'package:sellune/features/seller/seller_api.dart';
import 'package:sellune/features/seller/cancel_request_detail/seller_cancel_request_detail_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(
    () => SharedPreferences.setMockInitialValues({'sellerAccessToken': 'test'}),
  );
  for (final includeReservationId in [true, false]) {
    test(
      'cancellation loads original answers, response ID present: $includeReservationId',
      () async {
        final paths = <String>[];
        final api = SellerCancelRequestDetailApi(
          client: ApiClient(
            httpClient: MockClient((request) async {
              paths.add(request.url.path);
              final Object data;
              switch (request.url.path) {
                case '/api/seller/me/cancellation-requests/42':
                  data = {
                    if (includeReservationId) 'reservationId': 7,
                    'reason': '시간 변경',
                    'paymentAmount': 60000,
                    'preQuestionAnswers': [],
                    'questionContents': [],
                  };
                case '/api/seller/me/reservations/7':
                  data = {
                    'productId': 2,
                    'topicCode': 'TOPIC_2',
                    'currentSituation': '다시 연락하고 싶어요.',
                    'preQuestionAnswers': [],
                    'questions': [
                      {'no': 1, 'content': '언제 연락할까요?'},
                    ],
                    'reason': '덮어쓰면 안 됨',
                    'paymentAmount': 0,
                  };
                case '/api/seller/me/products':
                  data = [
                    {
                      'id': 2,
                      'topics': [
                        {'code': 'TOPIC_2', 'label': '재회운'},
                      ],
                    },
                  ];
                default:
                  throw StateError('Unexpected request: ${request.url}');
              }
              return http.Response(
                jsonEncode(data),
                200,
                headers: {'content-type': 'application/json; charset=utf-8'},
              );
            }),
          ),
        );
        final detail = await api.fetchDetail(
          const SellerQuestionApplication(
            reservationId: 7,
            changeRequestId: 42,
            number: 1,
            customerName: '고객',
            questionCount: 1,
          ),
        );
        expect(detail.topicAnswer, '재회운');
        expect(detail.situationAnswer, '다시 연락하고 싶어요.');
        expect(detail.questions, ['언제 연락할까요?']);
        expect(detail.cancelReason, '시간 변경');
        expect(detail.amount, '60000원');
        expect(paths, contains('/api/seller/me/reservations/7'));
      },
    );
  }
  test(
    'reservation lookup failure is reported instead of displaying blank answers',
    () async {
      final api = SellerCancelRequestDetailApi(
        client: ApiClient(
          httpClient: MockClient((request) async {
            if (request.url.path.contains('/cancellation-requests/')) {
              return http.Response('{"reservationId":7}', 200);
            }
            return http.Response('{"message":"Lookup failed"}', 500);
          }),
        ),
      );
      expect(
        api.fetchDetail(
          const SellerQuestionApplication(
            reservationId: 7,
            changeRequestId: 42,
            number: 1,
            customerName: '고객',
            questionCount: 1,
          ),
        ),
        throwsA(isA<ApiException>()),
      );
    },
  );
}
