import 'dart:convert';
import 'package:sellune/features/customer/reservation_detail/reservation_detail_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sellune/core/api/api_client.dart';
import 'package:sellune/features/customer/payment/payment_api.dart';
import 'package:sellune/features/customer/time_booking/time_booking_api.dart';
import 'package:sellune/features/customer/question_booking/question_booking_api.dart';
import 'package:sellune/features/seller/application_detail/seller_application_detail_api.dart';
import 'package:sellune/features/seller/channel_settings/seller_channel_settings_api.dart';
import 'package:sellune/features/seller/product_management/seller_product_management_api.dart';
import 'package:sellune/features/seller/available_time_settings/seller_available_time_settings_api.dart';

http.Response reply(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(
    () => SharedPreferences.setMockInitialValues({
      'sellerAccessToken': 'seller-test',
      'reservationAccessToken': 'reservation-test',
    }),
  );
  for (final status in ['승인대기', '예약확정', '고객취소']) {
    for (final count in [1, 3]) {
      test('reservation total uses estimatedAmount: $status, $count questions', () async {
        SharedPreferences.setMockInitialValues({'reservationOrderCode': 'order-test', 'reservationAccessToken': 'reservation-test'});
        var calls = 0;
        final api = ReservationDetailApi(client: ApiClient(httpClient: MockClient((request) async {
          calls++;
          expect(request.url.path, '/api/public/reservations/order-test');
          expect(request.url.queryParameters['token'], 'reservation-test');
          return reply({'status': status, 'productType': '질문제', 'questionCount': count,
            'estimatedAmount': count == 1 ? 15000 : 45000,
            'unitPrice': 999, 'amount': 111, 'originalAmount': 222, 'price': '잘못된 금액'});
        })));
        expect((await api.fetchReservation()).product.price, count == 1 ? '15,000원' : '45,000원');
        expect(calls, 1);
      });
    }
  }
  test('missing reservation total is not replaced with a unit price or zero', () async {
    SharedPreferences.setMockInitialValues({'reservationOrderCode': 'order-test', 'reservationAccessToken': 'reservation-test'});
    final api = ReservationDetailApi(client: ApiClient(httpClient: MockClient((_) async => reply({'unitPrice': 15000}))));
    expect((await api.fetchReservation()).product.price, '금액 확인 불가');
  });
  test('time dates use slot availability, never question-only date endpoint', () async {
    var slotsCalls = 0;
    final api = TimeBookingApi(client: ApiClient(httpClient: MockClient((r) async {
      if (r.url.path.endsWith('/page')) return reply({'products': [{'id': 1, 'type': '시간제', 'options': [{'id': 2, 'durationMin': 15, 'unitPrice': 15000}]}]});
      expect(r.url.path, endsWith('/availability'));
      slotsCalls++;
      final date = DateTime.parse(r.url.queryParameters['date']!);
      return reply([{'time': '10:00', 'available': date.weekday != DateTime.sunday}]);
    })));
    final dates = await api.fetchDateOptions();
    expect(dates, hasLength(7));
    expect(slotsCalls, 7);
    for (final date in dates) { expect(date.available, date.date!.weekday != DateTime.sunday); }
  });
  test('question schedule change sends a date without a time', () async {
    SharedPreferences.setMockInitialValues({
      'reservationOrderCode': 'order-test',
      'reservationAccessToken': 'reservation-test',
    });
    final api = ReservationDetailApi(
      client: ApiClient(
        httpClient: MockClient((request) async {
          expect(request.method, 'PUT');
          expect(
            request.url.path,
            '/api/public/reservations/order-test/schedule',
          );
          expect(request.url.queryParameters['token'], 'reservation-test');
          expect(jsonDecode(request.body), {'reservedDate': '2026-09-18'});
          return reply({});
        }),
      ),
    );
    await api.changeSchedule(date: '2026-09-18');
  });
  test('rejection sends structured reason with seller authorization', () async {
    final api = SellerApplicationDetailApi(
      client: ApiClient(
        httpClient: MockClient((r) async {
          expect(r.url.path, '/api/seller/me/reservations/7/reject');
          expect(r.headers['Authorization'], 'Bearer seller-test');
          expect(jsonDecode(r.body), {
            'reasonCode': 'OTHER',
            'message': '다른 일정',
          });
          return reply({});
        }),
      ),
    );
    await api.reject(7, reasonCode: 'OTHER', message: ' 다른 일정 ');
  });
  test('channel representative round trips', () async {
    final api = SellerChannelSettingsApi(
      client: ApiClient(
        httpClient: MockClient((r) async {
          final body = jsonDecode(r.body) as Map;
          expect(body['representative'], true);
          return reply({...body, 'channelId': 3});
        }),
      ),
    );
    final saved = await api.saveChannel(
      const SellerChannel(
        type: SellerChannelType.instagram,
        displayName: '문의',
        url: 'https://example.com',
        isRepresentative: true,
      ),
      displayOrder: 1,
    );
    expect(saved.isRepresentative, true);
    expect(saved.id, 3);
  });
  test('editing product preserves the option ID', () async {
    final product = {
      'productId': 1,
      'productType': '시간제',
      'options': [
        {'id': 42, 'durationMin': 25, 'unitPrice': 20000},
      ],
    };
    final api = SellerProductManagementApi(
      client: ApiClient(
        httpClient: MockClient((r) async {
          if (r.method == 'GET') return reply([product]);
          expect((jsonDecode(r.body)['options'] as List).single['id'], 42);
          return reply(product);
        }),
      ),
    );
    await api.saveProduct((await api.fetchProducts()).single);
  });
  test(
    'availability preserves server time interval and overnight dates',
    () async {
      final api = TimeBookingApi(
        client: ApiClient(
          httpClient: MockClient((r) async {
            expect(r.url.queryParameters['productOptionId'], '42');
            expect(r.url.queryParameters['date'], '2026-09-20');
            return reply([
              {
                'time': '23:50:00',
                'startsAt': '2026-09-20T23:50:00',
                'endsAt': '2026-09-21T00:15:00',
                'available': true,
              },
            ]);
          }),
        ),
      );
      final slots = await api.fetchTimeSlots(
        option: const TimeBookingOption(
          title: '25분',
          price: '20000',
          description: '',
          productId: 1,
          productOptionId: 42,
        ),
        date: BookingDateOption(
          weekday: '일',
          day: '20',
          date: DateTime(2026, 9, 20),
        ),
      );
      expect(slots.single.label, '23:50');
      expect(slots.single.displayRange, '23시 50분 - 다음 날 0시 15분');
    },
  );
  test(
    'question dates retain seven days with blocked and missing dates disabled',
    () async {
      final api = QuestionBookingApi(
        client: ApiClient(
          httpClient: MockClient(
            (r) async => r.url.path.endsWith('/page')
                ? reply({
                    'products': [
                      {
                        'id': 2,
                        'type': '질문제',
                        'unitPrice': 1000,
                        'maxQuestionCount': 3,
                      },
                    ],
                  })
                : reply([
                    {'date': r.url.queryParameters['from'], 'available': false},
                    {'date': r.url.queryParameters['to'], 'available': true},
                  ]),
          ),
        ),
      );
      final dates = await api.fetchDateOptions();
      expect(dates, hasLength(7));
      expect(dates.map((d) => d.available), [
        false,
        false,
        false,
        false,
        false,
        false,
        true,
      ]);
      for (var i = 1; i < dates.length; i++) {
        expect(dates[i].date!.difference(dates[i - 1].date!).inDays, 1);
      }
    },
  );
  test('weekly schedules retain next-day flag and holidays use bulk', () async {
    final api = SellerAvailableTimeSettingsApi(
      client: ApiClient(
        httpClient: MockClient((r) async {
          if (r.url.path.endsWith('/bulk')) {
            expect(jsonDecode(r.body), {
              'daysOfWeek': [1, 5],
            });
          } else {
            expect(jsonDecode(r.body), [
              {
                'dayOfWeek': 1,
                'startTime': '20:00',
                'endTime': '01:00',
                'endNextDay': true,
              },
            ]);
          }
          return reply([]);
        }),
      ),
    );
    await api.saveRegularClosedDays({
      SellerClosedDay.monday,
      SellerClosedDay.friday,
    });
    await api.saveReservationTimeSettings(
      slotsByDay: {
        SellerClosedDay.monday: [
          const SellerReservationTimeSlot(startMinute: 1200, endMinute: 1500),
        ],
      },
      closedDays: {},
    );
  });
  for (final real in [false, true]) {
    test(
      'payment mode ${real ? 'point3 blocks fake capture' : 'mock requires confirmed status and token'}',
      () async {
        var captures = 0;
        final api = PaymentApi(
          client: ApiClient(
            httpClient: MockClient((r) async {
              expect(r.headers['X-Reservation-Token'], 'reservation-test');
              if (r.url.path.endsWith('/sessions')) {
                return reply({
                  'paymentId': 10,
                  'sessionId': 's',
                  'paymentMode': real ? 'point3' : 'mock',
                  'clientCheckoutRequired': real,
                });
              }
              captures++;
              expect(jsonDecode(r.body), {'sessionId': 's'});
              return reply({'status': '결제완료'});
            }),
          ),
        );
        if (real) {
          await expectLater(api.captureMock(1), throwsA(isA<ApiException>()));
          expect(captures, 0);
        } else {
          await api.captureMock(1);
          expect(captures, 1);
        }
      },
    );
  }
}
