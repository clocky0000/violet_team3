import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

class SellerNotificationHistoryApi {
  SellerNotificationHistoryApi({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<SellerNotificationHistory>> fetchNotifications(
    int? reservationId,
  ) async {
    if (reservationId == null || reservationId <= 0) {
      return const [];
    }
    try {
      final list = await _client.getList(
        '/api/seller/me/reservations/$reservationId/notifications',
        authenticated: true,
      );
      return list
          .whereType<Map<String, dynamic>>()
          .map(SellerNotificationHistory.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

class SellerNotificationHistory {
  const SellerNotificationHistory({
    required this.type,
    required this.status,
    required this.channel,
    required this.recipientPhone,
    required this.requestedAt,
    required this.sentAt,
    required this.failureMessage,
    required this.attempts,
  });

  final String type;
  final String status;
  final String channel;
  final String recipientPhone;
  final String requestedAt;
  final String sentAt;
  final String failureMessage;
  final int attempts;

  factory SellerNotificationHistory.fromJson(Map<String, dynamic> json) {
    return SellerNotificationHistory(
      type: stringValue(json, 'type'),
      status: stringValue(json, 'status'),
      channel: stringValue(json, 'channel', 'SMS'),
      recipientPhone: stringValue(json, 'recipientPhone'),
      requestedAt: formatKoreanDateTime(stringValue(json, 'requestedAt')),
      sentAt: formatKoreanDateTime(stringValue(json, 'sentAt')),
      failureMessage: stringValue(json, 'failureMessage'),
      attempts: intValue(json, 'attempts'),
    );
  }
}
