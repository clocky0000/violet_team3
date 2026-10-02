import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sellune/core/api/api_client.dart';
import 'package:sellune/core/widgets/daily_tarot_picker.dart';

void main() {
  testWidgets('waits for API and crossfades without another draw', (tester) async {
    SharedPreferences.setMockInitialValues({'reservationPaymentId': 10, 'reservationAccessToken': 'test'});
    final response = Completer<http.Response>();
    var calls = 0;
    final api = ApiClient(httpClient: MockClient((r) { calls++; return response.future; }));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: DailyTarotPicker(api: api)))));
    await tester.tap(find.byKey(const ValueKey('daily-tarot-card-0')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('daily-tarot-result')), findsNothing);
    expect(find.text('선택한 카드의 결과를 확인하고 있어요'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('daily-tarot-card-1')));
    expect(calls, 1);
    response.complete(http.Response(jsonEncode({'cardCode': 'THE_STAR', 'cardNameKo': '별', 'cardNameEn': 'THE STAR', 'message': '서버 결과'}), 200, headers: {'content-type': 'application/json; charset=utf-8'}));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.byKey(const ValueKey('daily-tarot-selection')), findsOneWidget);
    expect(find.byKey(const ValueKey('daily-tarot-result')), findsOneWidget);
    final fading = tester.widgetList<FadeTransition>(find.byType(FadeTransition));
    expect(fading.any((w) => w.opacity.value > 0 && w.opacity.value < 1), isTrue);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('daily-tarot-selection')), findsNothing);
    expect(find.text('서버 결과'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'reveals server result instead of selected position and blocks second draw',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'reservationPaymentId': 10,
        'reservationAccessToken': 'test',
      });
      var calls = 0;
      final api = ApiClient(
        httpClient: MockClient((r) async {
          calls++;
          expect(jsonDecode(r.body), {'selectedPosition': 1});
          return http.Response(
            jsonEncode({
              'cardCode': 'THE_STAR',
              'cardNameKo': '별',
              'cardNameEn': 'THE STAR',
              'message': '서버 결과',
              'keywords': ['희망'],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: DailyTarotPicker(api: api)),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('daily-tarot-card-0')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('별 · THE STAR'), findsOneWidget);
      expect(find.text('서버 결과'), findsOneWidget);
      expect(calls, 1);
      expect(tester.takeException(), isNull);
    },
  );
}
