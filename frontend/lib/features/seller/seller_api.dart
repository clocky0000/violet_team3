import '../../core/scheduling/booking_time_interval.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_utils.dart';

class SellerBooking {
  const SellerBooking({
    required this.customerName,
    required this.topic,
    required this.time,
    required this.memo,
  });

  final String customerName;
  final String topic;
  final String time;
  final String memo;
}

class SellerScheduleDay {
  const SellerScheduleDay({
    required this.weekday,
    required this.day,
    required this.month,
    this.isToday = false,
  });

  final String weekday;
  final int day;
  final int month;
  final bool isToday;

  String get monthLabel => '$month월';
}

class SellerScheduleBooking {
  const SellerScheduleBooking({
    this.reservationId,
    this.changeRequestId,
    required this.customerName,
    required this.method,
    required this.durationMinutes,
    required this.status,
    required this.startSlot,
    this.startMinute,
    this.dayIndex = 0,
  });

  final int? reservationId;
  final int? changeRequestId;
  final String customerName;
  final String method;
  final int durationMinutes;
  final String status;
  final int startSlot;
  final int? startMinute;
  final int dayIndex;
}

class SellerQuestionApplication {
  const SellerQuestionApplication({
    this.reservationId,
    this.changeRequestId,
    required this.number,
    required this.customerName,
    required this.questionCount,
    this.status = 'waiting',
  });

  final int? reservationId;
  final int? changeRequestId;
  final int number;
  final String customerName;
  final int questionCount;
  final String status;
}

class SellerMetric {
  const SellerMetric({required this.label, required this.value});

  final String label;
  final String value;
}

class SellerApi {
  SellerApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<SellerMetric>> fetchMetrics() async {
    final timetable = await fetchScheduleBookings();
    final questions = await fetchQuestionApplications();
    final todayCount = timetable
        .where((booking) => booking.dayIndex == 0)
        .length;
    final confirmed = timetable
        .where(
          (booking) =>
              booking.status == 'confirmed' || booking.status == 'complete',
        )
        .length;
    final rate = timetable.isEmpty
        ? 0
        : (confirmed / timetable.length * 100).round();
    return [
      SellerMetric(label: '오늘 예약', value: '$todayCount건'),
      SellerMetric(label: '예약 확정률', value: '$rate%'),
      SellerMetric(label: '질문 신청', value: '${questions.length}건'),
    ];
  }

  Future<List<SellerScheduleDay>> fetchScheduleDays() async {
    final today = DateTime.now();
    return List.generate(7, (index) {
      final date = DateTime(today.year, today.month, today.day + index);
      return SellerScheduleDay(
        weekday: index == 0 ? '오늘' : weekdayLabel(date),
        day: date.day,
        month: date.month,
        isToday: index == 0,
      );
    });
  }

  Future<List<SellerScheduleBooking>> fetchScheduleBookings() async {
    final today = DateTime.now();
    final from = _dateQuery(today);
    final to = _dateQuery(today.add(const Duration(days: 6)));
    final response = await _client.getList(
      '/api/seller/me/timetable',
      authenticated: true,
      query: {'from': from, 'to': to},
    );
    return response
        .whereType<Map<String, dynamic>>()
        .map((json) => _scheduleBookingFromJson(json, today))
        .toList();
  }

  Future<List<SellerQuestionApplication>> fetchQuestionApplications({
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final today = DateTime.now();
    final start = fromDate ?? DateTime(today.year, today.month, today.day);
    final end = toDate ?? start.add(const Duration(days: 6));
    final from = _dateQuery(start);
    final to = _dateQuery(end);
    final responses = await Future.wait([
      _client.getList(
        '/api/seller/me/questions',
        authenticated: true,
        query: {'from': from, 'to': to},
      ),
      _client.getList(
        '/api/seller/me/cancellation-requests',
        authenticated: true,
      ),
    ]);

    final questions = responses[0]
        .whereType<Map<String, dynamic>>()
        .map((json) => _questionApplicationFromJson(json, 0))
        .toList();
    final questionCancellationRequests = responses[1]
        .whereType<Map<String, dynamic>>()
        .where(_isPendingQuestionCancellation)
        .where((json) {
          final date = stringValue(json, 'reservedDate');
          return date.isNotEmpty &&
              date.compareTo(from) >= 0 &&
              date.compareTo(to) <= 0;
        })
        .map(_questionCancellationFromJson);
    final byReservationId = {
      for (final question in questions)
        if (question.reservationId != null) question.reservationId!: question,
    };

    for (final request in questionCancellationRequests) {
      final reservationId = request.reservationId;
      if (reservationId != null && byReservationId.containsKey(reservationId)) {
        final index = questions.indexOf(byReservationId[reservationId]!);
        questions[index] = request;
      } else {
        questions.add(request);
      }
    }

    return [
      for (final entry in questions.indexed)
        _renumberQuestionApplication(entry.$2, entry.$1 + 1),
    ];
  }

  Future<List<SellerBooking>> fetchTodayBookings() async {
    final today = DateTime.now();
    final response = await _client.getList(
      '/api/seller/me/timetable',
      authenticated: true,
      query: {'from': _dateQuery(today), 'to': _dateQuery(today)},
    );
    return response.whereType<Map<String, dynamic>>().map((json) {
      return SellerBooking(
        customerName: stringValue(json, 'customerName'),
        topic: stringValue(json, 'topicOther', stringValue(json, 'topicCode')),
        time: stringValue(json, 'time'),
        memo: stringValue(
          json,
          'currentSituation',
          stringValue(json, 'customerMemo'),
        ),
      );
    }).toList();
  }

  Future<List<Map<String, dynamic>>> fetchChangeRequests() async {
    final response = await _client.getList(
      '/api/seller/me/change-requests',
      authenticated: true,
    );
    return response.whereType<Map<String, dynamic>>().toList();
  }

  Future<void> decideChangeRequest(
    int changeRequestId, {
    required bool approve,
    String? reason,
  }) async {
    await _client.postJson(
      '/api/seller/me/change-requests/$changeRequestId/decision',
      authenticated: true,
      body: {'decision': approve ? 'APPROVE' : 'REJECT', 'reason': reason},
    );
  }

  SellerScheduleBooking _scheduleBookingFromJson(
    Map<String, dynamic> json,
    DateTime today,
  ) {
    final date = DateTime.tryParse(stringValue(json, 'date'));
    final dayIndex = date == null
        ? 0
        : date.difference(DateTime(today.year, today.month, today.day)).inDays;
    return SellerScheduleBooking(
      reservationId: intValue(json, 'reservationId'),
      changeRequestId: _changeRequestId(json),
      customerName: stringValue(json, 'customerName'),
      method: stringValue(json, 'contactMethod'),
      durationMinutes: intValue(json, 'durationMin', 30),
      status: _changeRequestId(json) == null
          ? normalizeSellerStatus(stringValue(json, 'status'))
          : 'cancelRequested',
      startSlot: startSlotFromTime(stringValue(json, 'time')),
      startMinute: clockMinutes(stringValue(json, 'time')),
      dayIndex: dayIndex.clamp(0, 6),
    );
  }

  int? _changeRequestId(Map<String, dynamic> json) {
    final directId = intValue(json, 'changeRequestId');
    if (directId > 0) {
      return directId;
    }

    final requests = json['changeRequests'];
    if (requests is! List) {
      return null;
    }

    for (final request in requests.whereType<Map<String, dynamic>>()) {
      final type = stringValue(
        request,
        'type',
        stringValue(request, 'requestType'),
      );
      final status = stringValue(request, 'status');
      if (type == '취소' || type == 'CANCEL' || type == 'CANCELLATION') {
        if (status.isNotEmpty &&
            status != '요청' &&
            status != 'PENDING' &&
            status != 'REQUESTED') {
          continue;
        }
        final id = intValue(
          request,
          'changeRequestId',
          intValue(request, 'id'),
        );
        if (id > 0) {
          return id;
        }
      }
    }
    return null;
  }

  SellerQuestionApplication _questionApplicationFromJson(
    Map<String, dynamic> json,
    int number,
  ) {
    final status = stringValue(json, 'status');
    final changeRequestId = _changeRequestId(json);
    return SellerQuestionApplication(
      reservationId: intValue(json, 'reservationId'),
      changeRequestId: changeRequestId,
      number: number,
      customerName: stringValue(json, 'customerName'),
      questionCount: intValue(json, 'questionCount'),
      status: changeRequestId == null
          ? normalizeSellerStatus(status)
          : 'cancelRequested',
    );
  }

  bool _isPendingQuestionCancellation(Map<String, dynamic> json) {
    final productType = stringValue(json, 'productType');
    if (!_isQuestionType(productType)) {
      return false;
    }

    final status = stringValue(json, 'status');
    return status == '요청' || status == 'PENDING' || status == 'REQUESTED';
  }

  bool _isQuestionType(String value) {
    return value.contains('질문') ||
        value == 'QUESTION' ||
        value == 'QUESTION_BASED';
  }

  SellerQuestionApplication _questionCancellationFromJson(
    Map<String, dynamic> json,
  ) {
    return SellerQuestionApplication(
      reservationId: intValue(json, 'reservationId'),
      changeRequestId: intValue(json, 'changeRequestId'),
      number: 0,
      customerName: stringValue(json, 'customerName'),
      questionCount: intValue(json, 'questionCount'),
      status: 'cancelRequested',
    );
  }

  SellerQuestionApplication _renumberQuestionApplication(
    SellerQuestionApplication application,
    int number,
  ) {
    return SellerQuestionApplication(
      reservationId: application.reservationId,
      changeRequestId: application.changeRequestId,
      number: number,
      customerName: application.customerName,
      questionCount: application.questionCount,
      status: application.status,
    );
  }

  String _dateQuery(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
}
