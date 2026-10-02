import 'package:sellune/features/customer/booking_pre_questions.dart';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sellune/core/api/api_client.dart';
import 'package:sellune/features/customer/booking_topic.dart';
import 'package:sellune/features/customer/question_booking/question_booking_api.dart';
import 'package:sellune/features/customer/time_booking/time_booking_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('server custom topic labels and codes remain unchanged', () {
    final topics = BookingTopic.fromProduct({'topics': [
      {'code': 'CUSTOM_37', 'label': '이직 상담'},
      {'code': '기타', 'label': '기타'},
    ]});
    expect(topics.map((t) => t.code), ['CUSTOM_37', '기타']);
    expect(topics.first.label, '이직 상담');
    expect(topics.last.isOther, true);
    expect(BookingTopic.fromProduct({}), isEmpty);
  });
  test('pre-question order, required validation, and answer payload', () {
    final questions = BookingPreQuestion.fromProduct({'questions': [
      {'id': 6, 'text': 'Optional', 'required': false, 'displayOrder': 1},
      {'id': 5, 'text': 'Required', 'required': true, 'displayOrder': 0},
    ]});
    expect(questions.first.id, 5);
    expect(preQuestionsValid(questions, {}), false);
    expect(preQuestionsValid(questions, {5: '   '}), false);
    expect(preQuestionsValid(questions, {5: '답변'}), true);
    expect(preQuestionPayload(questions, {5: ' 답변 '}), [
      {'no': 1, 'questionId': 5, 'answer': '답변'},
    ]);
  });
  for (final type in ['시간제', '질문제']) {
    test('$type submits selected server topic verbatim', () async {
      final client = ApiClient(httpClient: MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response(jsonEncode({'products': [{
            'id': 1, 'type': type, 'unitPrice': 7000, 'maxQuestionCount': 3,
            'topics': [{'code': 'CUSTOM_37', 'label': '이직 상담'}],
          }]}), 200, headers: {'content-type': 'application/json; charset=utf-8'});
        }
        expect(jsonDecode(request.body)['topicCode'], 'CUSTOM_37');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (type == '시간제') {
          expect(body.containsKey('questionCount'), isTrue);
          expect(body.containsKey('questionContents'), isTrue);
          expect(body['questionCount'], isNull);
          expect(body['questionContents'], isNull);
        } else {
          expect(body['questionCount'], 1);
          expect(body['questionContents'], isNotEmpty);
        }
        expect(jsonDecode(request.body)['preQuestionAnswers'], [{'no':1,'questionId':5,'answer':'답변'}]);
        return http.Response('{"orderCode":"test","accessToken":"test"}', 200);
      }));
      if (type == '시간제') {
        final api = TimeBookingApi(client: client);
        final form = await api.fetchBookingInfoFormConfig();
        await api.createReservation(
          option: const TimeBookingOption(title: '15분', price: '7000', description: '', productId: 1),
          date: BookingDateOption(weekday: '월', day: '14', date: DateTime(2026,9,14)),
          slot: const BookingTimeSlot(label: '20:00', available: true),
          contactMethod: BookingContactMethod.call, subject: form.availableSubjects.single,
          customerName: 'test', contactValue: '01000000000', notifyPhone: '01000000000',
          currentSituation: 'test', topicOther: '', preQuestionAnswers: const [{'no':1,'questionId':5,'answer':'답변'}], agreedTerms: true, agreedPrivacy: true,
        );
      } else {
        final api = QuestionBookingApi(client: client);
        final config = await api.fetchConfig();
        await api.createReservation(config: config, questionCount: 1,
          date: QuestionBookingDateOption(weekday: '월', day: '14', date: DateTime(2026,9,14)),
          topicCode: config.topics.single.code, customerName: 'test',
          contactValue: 'test', notifyPhone: '01000000000', currentSituation: 'test',
          topicOther: '', questions: ['test'], preQuestionAnswers: const [{'no':1,'questionId':5,'answer':'답변'}], agreedTerms: true, agreedPrivacy: true);
      }
    });
  }
}
