import '../seller_topic_label.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';
import '../seller_api.dart';

class SellerQuestionDetail {
  const SellerQuestionDetail({
    required this.customerName,
    required this.receivedAt,
    required this.schedule,
    required this.questionCount,
    required this.contactValue,
    required this.topicAnswer,
    required this.situationAnswer,
    required this.questions,
  });

  final String customerName;
  final String receivedAt;
  final String schedule;
  final int questionCount;
  final String contactValue;
  final String topicAnswer;
  final String situationAnswer;
  final List<String> questions;
}

class SellerQuestionDetailApi {
  SellerQuestionDetailApi({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<SellerQuestionDetail> fetchDetail(
    SellerQuestionApplication? application,
  ) async {
    final reservationId = application?.reservationId;
    if (application == null || reservationId == null || reservationId <= 0) {
      throw const ApiException('예약 ID가 없습니다.');
    }

    final json = await _client.getJson(
      '/api/seller/me/reservations/$reservationId',
      authenticated: true,
    );
    final topicLabel = await sellerTopicLabel(_client, json);
    return _fromJson({...json, '_topicDisplayLabel': topicLabel}, application);
  }

  Future<void> complete(int reservationId) async {
    await _client.postJson(
      '/api/seller/me/reservations/$reservationId/complete',
      authenticated: true,
    );
  }

  SellerQuestionDetail _fromJson(
    Map<String, dynamic> json,
    SellerQuestionApplication application,
  ) {
    return SellerQuestionDetail(
      customerName: stringValue(json, 'customerName'),
      receivedAt: formatKoreanDateTime(stringValue(json, 'requestedAt')),
      schedule: formatKoreanDate(stringValue(json, 'date')),
      questionCount: intValue(json, 'questionCount', application.questionCount),
      contactValue: stringValue(json, 'contactValue'),
      topicAnswer: stringValue(json, '_topicDisplayLabel'),
      situationAnswer: stringValue(json, 'currentSituation'),
      questions: _questions(json['questions']),
    );
  }

  List<String> _questions(Object? value) {
    if (value is List) {
      return value
          .map((item) {
            if (item is Map<String, dynamic>) {
              return stringValue(
                item,
                'content',
                stringValue(item, 'questionText'),
              );
            }
            return item.toString();
          })
          .where((text) => text.isNotEmpty)
          .toList();
    }
    return const [];
  }
}
