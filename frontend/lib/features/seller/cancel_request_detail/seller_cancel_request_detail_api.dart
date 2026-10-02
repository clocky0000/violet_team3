import '../seller_topic_label.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';
import '../../../core/widgets/application_badge.dart';
import '../applications/seller_applications_api.dart';
import '../seller_api.dart';

class SellerCancelRequestDetail {
  const SellerCancelRequestDetail({
    required this.customerName,
    required this.requestedAt,
    required this.receivedAt,
    required this.cancelReason,
    required this.schedule,
    required this.kind,
    required this.amount,
    required this.contactTitle,
    required this.contactValue,
    required this.topicAnswer,
    required this.situationAnswer,
    this.questions = const [],
  });

  final String customerName;
  final String requestedAt;
  final String receivedAt;
  final String cancelReason;
  final String schedule;
  final String kind;
  final String amount;
  final String contactTitle;
  final String contactValue;
  final String topicAnswer;
  final String situationAnswer;
  final List<String> questions;
}

class SellerCancelRequestDetailApi {
  SellerCancelRequestDetailApi({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<SellerCancelRequestDetail> fetchDetail(Object? request) async {
    final changeRequestId = _changeRequestId(request);
    if (changeRequestId == null || changeRequestId <= 0) {
      throw const ApiException('취소 요청 ID가 없습니다.');
    }

    final json = await _client.getJson(
      '/api/seller/me/cancellation-requests/$changeRequestId',
      authenticated: true,
    );
    // Cancellation details describe the change request, not the full answers.
    // Read those from the linked reservation, just like other detail screens.
    final reservationId = intValue(
      json,
      'reservationId',
      _reservationId(request),
    );
    final reservation = reservationId > 0
        ? await _client.getJson(
            '/api/seller/me/reservations/$reservationId',
            authenticated: true,
          )
        : json;
    final nested = reservation['preQuestionAnswers'];
    final answers = <String, dynamic>{
      if (nested is Map<String, dynamic>) ...nested,
      ...reservation,
    };
    // The canonical top-level fields take precedence over legacy nested answers.
    answers.remove('preQuestionAnswers');
    final topicLabel = await sellerTopicLabel(_client, answers);
    return _fromRequestJson({
      ...json,
      '_topicDisplayLabel': topicLabel,
      'currentSituation': answers['currentSituation'],
      'questionContents': reservation['questions'] ?? json['questionContents'],
    }, request);
  }

  Future<void> decideCancellation(
    int changeRequestId, {
    required bool approve,
    String? reason,
  }) async {
    await _client.postJson(
      '/api/seller/me/change-requests/$changeRequestId/decision',
      authenticated: true,
      body: {
        'decision': approve ? '승인' : '거절',
        'reason': reason ?? (approve ? '취소 승인' : '취소 거절'),
      },
    );
  }

  SellerCancelRequestDetail _fromRequestJson(
    Map<String, dynamic> json,
    Object? request,
  ) {
    final isQuestion = request is SellerApplication
        ? request.type == ApplicationType.question
        : request is SellerQuestionApplication ||
              _isQuestionType(stringValue(json, 'productType'));
    final contactMethod = stringValue(json, 'contactMethod');
    return SellerCancelRequestDetail(
      customerName: stringValue(json, 'customerName', _customerName(request)),
      requestedAt: formatKoreanDateTime(stringValue(json, 'requestedAt')),
      receivedAt: formatKoreanDateTime(stringValue(json, 'receivedAt')),
      cancelReason: stringValue(json, 'reason'),
      schedule: _schedule(json, includeTime: !isQuestion),
      kind: isQuestion
          ? '질문제 ・ 질문 ${intValue(json, 'questionCount', _questionCount(request))}개'
          : '시간제 ・ ${intValue(json, 'durationMin', _durationMinutes(request))}분 ・ $contactMethod',
      amount: '${intValue(json, 'paymentAmount')}원',
      contactTitle: contactMethod == '카톡' ? '답변 받을 카카오톡' : '상담 연락처',
      contactValue: stringValue(json, 'contactValue'),
      topicAnswer: stringValue(json, '_topicDisplayLabel'),
      situationAnswer: stringValue(json, 'currentSituation'),
      questions: _questions(json['questionContents']),
    );
  }

  int? _changeRequestId(Object? request) {
    return switch (request) {
      SellerApplication(:final changeRequestId) => changeRequestId,
      SellerScheduleBooking(:final changeRequestId) => changeRequestId,
      SellerQuestionApplication(:final changeRequestId) => changeRequestId,
      _ => null,
    };
  }

  int _reservationId(Object? request) {
    return switch (request) {
      SellerApplication(:final reservationId) => reservationId ?? 0,
      SellerScheduleBooking(:final reservationId) => reservationId ?? 0,
      SellerQuestionApplication(:final reservationId) => reservationId ?? 0,
      _ => 0,
    };
  }

  String _customerName(Object? request) {
    return switch (request) {
      SellerApplication(:final customerName) => customerName,
      SellerScheduleBooking(:final customerName) => customerName,
      SellerQuestionApplication(:final customerName) => customerName,
      _ => '',
    };
  }

  int _questionCount(Object? request) {
    return switch (request) {
      SellerApplication(:final questionCount) => questionCount ?? 0,
      SellerQuestionApplication(:final questionCount) => questionCount,
      _ => 0,
    };
  }

  int _durationMinutes(Object? request) {
    return switch (request) {
      SellerApplication(:final durationMinutes) => durationMinutes ?? 30,
      SellerScheduleBooking(:final durationMinutes) => durationMinutes,
      _ => 30,
    };
  }

  bool _isQuestionType(String value) {
    return value == '질문제' || value == 'QUESTION' || value == 'QUESTION_BASED';
  }

  String _schedule(Map<String, dynamic> json, {required bool includeTime}) {
    final date = formatKoreanDate(stringValue(json, 'reservedDate'));
    if (!includeTime) {
      return date;
    }
    return '$date ・ ${stringValue(json, 'reservedTime')}';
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
