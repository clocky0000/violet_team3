import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sellune/core/api/api_client.dart';
import 'package:sellune/features/seller/seller_topic_label.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(
    () => SharedPreferences.setMockInitialValues({'sellerAccessToken': 'test'}),
  );
  ApiClient client(List<Object> products) => ApiClient(
    httpClient: MockClient((r) async {
      expect(r.url.path, '/api/seller/me/products');
      return http.Response(
        jsonEncode(products),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }),
  );
  final products = [
    {
      'id': 1,
      'topics': [
        {'topicCode': 'LOVE', 'label': '재회운'},
        {'topicCode': 'TOPIC_2', 'label': '연애운'},
      ],
    },
    {
      'id': 2,
      'topics': [
        {'topicCode': 'TOPIC_2', 'label': '합격운'},
      ],
    },
  ];
  test(
    'custom codes use the corresponding product label, including LOVE',
    () async {
      for (final entry in [('LOVE', '재회운'), ('TOPIC_2', '연애운')]) {
        final reservation = {
          'productId': 1,
          'topicCode': entry.$1,
          'topicOther': '',
        };
        expect(await sellerTopicLabel(client(products), reservation), entry.$2);
        expect(reservation['topicCode'], entry.$1);
      }
      expect(
        await sellerTopicLabel(client(products), {
          'productId': 2,
          'topicCode': 'TOPIC_2',
        }),
        '합격운',
      );
    },
  );
  test(
    'snapshot label and custom other answer do not need a product request',
    () async {
      final noRequest = ApiClient(
        httpClient: MockClient(
          (_) async => throw StateError('Unexpected lookup'),
        ),
      );
      expect(
        await sellerTopicLabel(noRequest, {
          'topicCode': 'TOPIC_2',
          'topicLabel': '예약 당시 이름',
        }),
        '예약 당시 이름',
      );
      expect(
        await sellerTopicLabel(noRequest, {
          'preQuestionAnswers': {'topicCode': 'ETC', 'topicOther': '직접 입력한 내용'},
        }),
        '직접 입력한 내용',
      );
    },
  );
  test(
    'ambiguous or unknown custom codes never show internal values',
    () async {
      expect(
        await sellerTopicLabel(client(products), {'topicCode': 'TOPIC_2'}),
        '주제 확인 불가',
      );
      expect(
        await sellerTopicLabel(client(products), {'topicCode': 'TOPIC_99'}),
        '주제 확인 불가',
      );
      expect(await sellerTopicLabel(client([]), {'topicCode': 'LOVE'}), '연애운');
    },
  );
  test('cancellation answers resolve using the parent product id', () async {
    expect(
      await sellerTopicLabel(client(products), {
        'productId': 1,
        'preQuestionAnswers': {'topicCode': 'TOPIC_2'},
      }),
      '연애운',
    );
  });
}
