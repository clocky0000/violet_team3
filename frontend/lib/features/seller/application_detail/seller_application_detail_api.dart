import '../seller_topic_label.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';
import '../../../core/widgets/application_badge.dart';
import '../applications/seller_applications_api.dart';

class SellerApplicationDetail {
  const SellerApplicationDetail({
    required this.customerName,
    required this.receivedAt,
    required this.schedule,
    required this.kind,
    required this.contactTitle,
    required this.contactValue,
    required this.topicAnswer,
    required this.situationAnswer,
    this.questions = const [],
  });

  final String customerName;
  final String receivedAt;
  final String schedule;
  final String kind;
  final String contactTitle;
  final String contactValue;
  final String topicAnswer;
  final String situationAnswer;
  final List<String> questions;
}

class SellerApplicationDetailApi {
  SellerApplicationDetailApi({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<SellerApplicationDetail> fetchDetail(
    SellerApplication? application,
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

  Future<void> approve(int reservationId) async {
    await _client.postJson(
      '/api/seller/me/reservations/$reservationId/approve',
      authenticated: true,
      body: {'reason': null},
    );
  }

  Future<void> reject(
    int reservationId, {
    required String reasonCode,
    required String message,
  }) async {
    await _client.postJson(
      '/api/seller/me/reservations/$reservationId/reject',
      authenticated: true,
      body: {'reasonCode': reasonCode, 'message': message.trim()},
    );
  }

  SellerApplicationDetail _fromJson(
    Map<String, dynamic> json,
    SellerApplication application,
  ) {
    final isQuestion = application.type == ApplicationType.question;
    return SellerApplicationDetail(
      customerName: stringValue(json, 'customerName'),
      receivedAt: formatKoreanDateTime(stringValue(json, 'requestedAt')),
      schedule: _schedule(json, includeTime: !isQuestion),
      kind: isQuestion
          ? '질문제 ・ 질문 ${intValue(json, 'questionCount')}개'
          : '시간제 ・ ${intValue(json, 'durationMin', 30)}분 ・ ${stringValue(json, 'contactMethod')}',
      contactTitle: stringValue(json, 'contactMethod') == '카톡'
          ? '답변 받을 카카오톡'
          : '상담 연락처',
      contactValue: stringValue(json, 'contactValue'),
      topicAnswer: stringValue(json, '_topicDisplayLabel'),
      situationAnswer: stringValue(json, 'currentSituation'),
      questions: _questions(json['questions']),
    );
  }

  String _schedule(Map<String, dynamic> json, {required bool includeTime}) {
    final date = formatKoreanDate(stringValue(json, 'date'));
    if (!includeTime) {
      return date;
    }
    return '$date ・ ${stringValue(json, 'time')}';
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
