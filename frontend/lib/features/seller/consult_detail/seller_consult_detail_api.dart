import '../seller_topic_label.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';
import '../seller_api.dart';

class SellerConsultDetail {
  const SellerConsultDetail({
    required this.customerName,
    required this.receivedAt,
    required this.schedule,
    required this.durationMinutes,
    required this.method,
    required this.contactTitle,
    required this.contactValue,
    required this.topicAnswer,
    required this.situationAnswer,
  });

  final String customerName;
  final String receivedAt;
  final String schedule;
  final int durationMinutes;
  final String method;
  final String contactTitle;
  final String contactValue;
  final String topicAnswer;
  final String situationAnswer;
}

class SellerConsultDetailApi {
  SellerConsultDetailApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<SellerConsultDetail> fetchDetail(
    SellerScheduleBooking? booking,
  ) async {
    final reservationId = booking?.reservationId;
    if (booking == null || reservationId == null || reservationId <= 0) {
      throw const ApiException('예약 ID가 없습니다.');
    }

    final json = await _client.getJson(
      '/api/seller/me/reservations/$reservationId',
      authenticated: true,
    );
    final topicLabel = await sellerTopicLabel(_client, json);
    return _fromJson({...json, '_topicDisplayLabel': topicLabel}, booking);
  }

  Future<void> complete(int reservationId) async {
    await _client.postJson(
      '/api/seller/me/reservations/$reservationId/complete',
      authenticated: true,
    );
  }

  SellerConsultDetail _fromJson(
    Map<String, dynamic> json,
    SellerScheduleBooking booking,
  ) {
    final method = stringValue(json, 'contactMethod', booking.method);
    return SellerConsultDetail(
      customerName: stringValue(json, 'customerName'),
      receivedAt: formatKoreanDateTime(stringValue(json, 'requestedAt')),
      schedule:
          '${formatKoreanDate(stringValue(json, 'date'))} ・ ${stringValue(json, 'time')}',
      durationMinutes: intValue(json, 'durationMin', booking.durationMinutes),
      method: method,
      contactTitle: method == '카톡' ? '답변 받을 카카오톡' : '상담 연락처',
      contactValue: stringValue(json, 'contactValue'),
      topicAnswer: stringValue(json, '_topicDisplayLabel'),
      situationAnswer: stringValue(json, 'currentSituation'),
    );
  }
}
