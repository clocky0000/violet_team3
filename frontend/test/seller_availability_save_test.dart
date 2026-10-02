import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sellune/core/api/api_client.dart';
import 'package:sellune/features/seller/available_time_settings/seller_available_time_settings_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(
    () => SharedPreferences.setMockInitialValues({'sellerAccessToken': 'test'}),
  );
  test('weekly array response saves custom hours and reloads them', () async {
    List<dynamic> saved = [];
    final api = SellerAvailableTimeSettingsApi(
      client: ApiClient(
        httpClient: MockClient((request) async {
          expect(request.url.path, '/api/seller/me/availability/weekly');
          if (request.method == 'PUT') saved = jsonDecode(request.body) as List;
          return http.Response(jsonEncode(saved), 200);
        }),
      ),
    );
    final result = await api.saveReservationTimeSettings(
      slotsByDay: {
        SellerClosedDay.monday: [
          const SellerReservationTimeSlot(startMinute: 540, endMinute: 1080),
        ],
        SellerClosedDay.friday: [
          const SellerReservationTimeSlot(startMinute: 1200, endMinute: 1500),
        ],
        SellerClosedDay.sunday: [
          const SellerReservationTimeSlot(startMinute: 600, endMinute: 1320),
        ],
      },
      closedDays: {SellerClosedDay.sunday},
    );
    expect(saved.length, 2);
    expect(saved.first['startTime'], '09:00');
    expect(saved.first['endTime'], '18:00');
    expect(result.slotsByDay[SellerClosedDay.monday]!.single.startMinute, 540);
    final reloaded = await api.fetchReservationTimeSettings();
    expect(reloaded.slotsByDay[SellerClosedDay.monday]!.single.endMinute, 1080);
    expect(reloaded.slotsByDay[SellerClosedDay.friday]!.single.endMinute, 1500);
    expect(
      reloaded.slotsByDay[SellerClosedDay.sunday]!.single.startMinute,
      isNull,
    );
  });
  test('regular holiday bulk save accepts its array response', () async {
    final api = SellerAvailableTimeSettingsApi(
      client: ApiClient(
        httpClient: MockClient((request) async {
          expect(jsonDecode(request.body), {
            'daysOfWeek': [7],
          });
          return http.Response('[{"dayOfWeek":7,"active":true}]', 200);
        }),
      ),
    );
    await api.saveRegularClosedDays({SellerClosedDay.sunday});
  });
  test('server validation failures remain errors', () async {
    final api = SellerAvailableTimeSettingsApi(
      client: ApiClient(
        httpClient: MockClient(
          (_) async => http.Response('{"message":"Invalid time"}', 400),
        ),
      ),
    );
    await expectLater(
      api.saveReservationTimeSettings(slotsByDay: {}, closedDays: {}),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 400)),
    );
  });
}
