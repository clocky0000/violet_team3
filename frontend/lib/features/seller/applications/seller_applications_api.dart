import '../../../core/widgets/application_badge.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

class SellerApplication {
  const SellerApplication.time({
    this.reservationId,
    this.changeRequestId,
    required this.customerName,
    required this.date,
    required this.time,
    required this.durationMinutes,
    required this.method,
    this.status = 'waiting',
  }) : type = ApplicationType.time,
       questionCount = null;

  const SellerApplication.question({
    this.reservationId,
    this.changeRequestId,
    required this.customerName,
    required this.date,
    required this.questionCount,
    this.status = 'waiting',
  }) : type = ApplicationType.question,
       time = null,
       durationMinutes = null,
       method = null;

  final int? reservationId;
  final int? changeRequestId;
  final ApplicationType type;
  final String customerName;
  final String date;
  final String? time;
  final int? durationMinutes;
  final String? method;
  final int? questionCount;
  final String status;
}

class SellerApplicationsApi {
  SellerApplicationsApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<SellerApplication>> fetchApplications() async {
    final applications = <SellerApplication>[];
    var page = 0;
    while (true) {
      final response = await _client.getJson(
        '/api/seller/me/reservation-applications',
        authenticated: true,
        query: {'status': '승인대기', 'page': '$page', 'size': '50'},
      );
      final items = (response['items'] as List? ?? [])
          .whereType<Map<String, dynamic>>();
      for (final item in items) {
        final json = {
          ...item,
          'date': item['reservedDate'],
          'time': item['reservedTime'],
        };
        applications.add(
          stringValue(item, 'productType').contains('질문') ||
                  stringValue(item, 'productType') == 'QUESTION'
              ? _questionApplication(json, fallbackStatus: 'waiting')
              : _timeApplication(json, fallbackStatus: 'waiting'),
        );
      }
      if (++page >= intValue(response, 'totalPages', 1)) break;
    }
    final cancellations = await _client.getList(
      '/api/seller/me/cancellation-requests',
      authenticated: true,
    );
    applications.addAll(
      cancellations
          .whereType<Map<String, dynamic>>()
          .where(_isPendingCancellation)
          .map(_cancelApplication),
    );
    return applications;
  }

  Future<Map<String, dynamic>> fetchSummary() =>
      _client.getJson('/api/seller/me/request-summary', authenticated: true);

  bool _isPendingCancellation(Map<String, dynamic> json) {
    final status = stringValue(json, 'status');
    return status == '요청' || status == 'PENDING' || status == 'REQUESTED';
  }

  SellerApplication _cancelApplication(Map<String, dynamic> json) {
    final productType = stringValue(json, 'productType');
    final isQuestion = productType.contains('질문') || productType == 'QUESTION';
    if (isQuestion) {
      return SellerApplication.question(
        reservationId: intValue(json, 'reservationId'),
        changeRequestId: intValue(json, 'changeRequestId'),
        customerName: stringValue(json, 'customerName'),
        date: formatKoreanDate(stringValue(json, 'reservedDate')),
        questionCount: intValue(json, 'questionCount'),
        status: 'cancelRequested',
      );
    }
    return SellerApplication.time(
      reservationId: intValue(json, 'reservationId'),
      changeRequestId: intValue(json, 'changeRequestId'),
      customerName: stringValue(json, 'customerName'),
      date: formatKoreanDate(stringValue(json, 'reservedDate')),
      time: stringValue(json, 'reservedTime'),
      durationMinutes: intValue(json, 'durationMin', 30),
      method: stringValue(json, 'contactMethod'),
      status: 'cancelRequested',
    );
  }

  SellerApplication _timeApplication(
    Map<String, dynamic> json, {
    required String fallbackStatus,
  }) {
    return SellerApplication.time(
      reservationId: intValue(json, 'reservationId'),
      customerName: stringValue(json, 'customerName'),
      date: formatKoreanDate(stringValue(json, 'date')),
      time: stringValue(json, 'time'),
      durationMinutes: intValue(json, 'durationMin', 30),
      method: stringValue(json, 'contactMethod'),
      status: normalizeSellerStatus(
        stringValue(json, 'status', fallbackStatus),
      ),
    );
  }

  SellerApplication _questionApplication(
    Map<String, dynamic> json, {
    required String fallbackStatus,
  }) {
    return SellerApplication.question(
      reservationId: intValue(json, 'reservationId'),
      customerName: stringValue(json, 'customerName'),
      date: formatKoreanDate(stringValue(json, 'date')),
      questionCount: intValue(json, 'questionCount'),
      status: normalizeSellerStatus(
        stringValue(json, 'status', fallbackStatus),
      ),
    );
  }
}
