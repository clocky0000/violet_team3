import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

class ReservationDetailApi {
  ReservationDetailApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<ReservationDetail> fetchReservation() async {
    final orderCode = await _client.reservationOrderCode();
    final token = await _client.reservationAccessToken();
    if (orderCode == null || token == null) {
      throw const ApiException('예약 조회 토큰이 없습니다.');
    }
    final json = await _client.getJson(
      '/api/public/reservations/$orderCode',
      query: {'token': token},
    );
    return _fromJson(json);
  }

  Future<void> cancel({String reason = '고객 요청'}) async {
    final orderCode = await _client.reservationOrderCode();
    final token = await _client.reservationAccessToken();
    if (orderCode == null || token == null) {
      throw const ApiException('예약 조회 토큰이 없습니다.');
    }
    await _client.postJson(
      '/api/public/reservations/$orderCode/cancel',
      query: {'token': token},
      body: {'reason': reason},
    );
  }

  Future<void> requestTimeChange({
    required String requestedDate,
    String? requestedTime,
    String reason = '고객 시간 변경 요청',
  }) async {
    final orderCode = await _client.reservationOrderCode();
    final token = await _client.reservationAccessToken();
    if (orderCode == null || token == null) {
      throw const ApiException('예약 조회 토큰이 없습니다.');
    }
    await _client.postJson(
      '/api/public/reservations/$orderCode/change-requests',
      query: {'token': token},
      body: {
        'type': '시간변경',
        'requestedDate': requestedDate,
        'requestedTime': requestedTime,
        'reason': reason,
      },
    );
  }

  Future<void> changeSchedule({required String date, String? time}) async {
    final code = await _client.reservationOrderCode();
    final token = await _client.reservationAccessToken();
    if (code == null || token == null) {
      throw const ApiException('예약 조회 토큰이 없습니다.');
    }
    await _client.putJson(
      '/api/public/reservations/$code/schedule',
      query: {'token': token},
      body: {'reservedDate': date, 'reservedTime': ?time},
    );
  }

  Future<void> updateReservation(Map<String, dynamic> body) async {
    final orderCode = await _client.reservationOrderCode();
    final token = await _client.reservationAccessToken();
    if (orderCode == null || token == null) {
      throw const ApiException('예약 조회 토큰이 없습니다.');
    }

    await _client.putJson(
      '/api/public/reservations/$orderCode',
      query: {'token': token},
      body: body,
    );
  }

  Future<ReservationRefundInfo?> fetchRefundInfo() async {
    try {
      final paymentId = await _client.reservationPaymentId();
      if (paymentId == null || paymentId <= 0) {
        return null;
      }
      final payment = await _client.getJson('/api/payments/$paymentId');
      final summary = await _client.getJson(
        '/api/payments/$paymentId/refund-summary',
      );
      final refunds = await _client.getList('/api/payments/$paymentId/refunds');
      return ReservationRefundInfo.fromJson(
        payment: payment,
        summary: summary,
        refunds: refunds,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> requestRefund({
    required int paymentId,
    required int amount,
    required String reason,
  }) async {
    await _client.postJson(
      '/api/payments/$paymentId/refunds',
      authenticated: true,
      body: {'amount': amount, 'reason': reason},
    );
  }

  Future<void> requestReservationRefund({required String reason}) async {
    await cancel(reason: reason);
  }

  ReservationDetail _fromJson(Map<String, dynamic> json) {
    final status = stringValue(json, 'status');
    final duration = json['durationMin'] == null
        ? '${intValue(json, 'questionCount')}질문'
        : '${intValue(json, 'durationMin')}분';
    return ReservationDetail(
      status: switch (status) {
        '예약확정' => ReservationDetailStatus.confirmed,
        '취소요청' ||
        '환불요청' ||
        '취소요청중' ||
        '환불요청중' => ReservationDetailStatus.cancelRequested,
        '고객취소' ||
        '거절' ||
        '예약취소' ||
        '취소완료' ||
        '환불완료' => ReservationDetailStatus.canceled,
        _ => ReservationDetailStatus.pendingApproval,
      },
      product: ReservationProductInfo(
        productId: json['productId'] as int?,
        productOptionId: json['productOptionId'] as int?,
        type: stringValue(json, 'productType'),
        duration: duration,
        price: _priceLabel(json),
      ),
      schedule: ReservationScheduleInfo(
        date: stringValue(
          json,
          'displayDate',
          _dateLabel(stringValue(json, 'date')),
        ),
        time: stringValue(
          json,
          'displayTime',
          _timeLabel(stringValue(json, 'time')),
        ),
      ),
      customer: ReservationCustomerInfo(
        name: stringValue(json, 'customerName'),
        contactMethod: stringValue(json, 'contactMethod'),
        consultationContact: stringValue(json, 'contactValue'),
        guideContact: stringValue(json, 'notifyPhone'),
      ),
    );
  }

  String _priceLabel(Map<String, dynamic> json) {
    // Reservation-time total, preserved by the backend after cancellation.
    final value = json['estimatedAmount'];
    final amount = value is int ? value : int.tryParse(value?.toString() ?? '');
    if (amount == null || amount < 0) return '금액 확인 불가';
    final source = amount.toString();
    final buffer = StringBuffer();
    for (var index = 0; index < source.length; index++) {
      final remaining = source.length - index;
      buffer.write(source[index]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(',');
      }
    }
    return '$buffer원';
  }

  String _dateLabel(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) {
      return value;
    }
    return '${date.month}월 ${date.day}일 ${weekdayLabel(date)}요일';
  }

  String _timeLabel(String value) {
    final parts = value.split(':');
    if (parts.length < 2) {
      return value;
    }
    return '${parts[0]}시 ${parts[1]}분';
  }
}

class ReservationDetail {
  const ReservationDetail({
    required this.status,
    required this.product,
    required this.schedule,
    required this.customer,
  });

  final ReservationDetailStatus status;
  final ReservationProductInfo product;
  final ReservationScheduleInfo schedule;
  final ReservationCustomerInfo customer;
}

class ReservationRefundInfo {
  const ReservationRefundInfo({
    required this.paymentStatus,
    required this.originalAmount,
    required this.refundedAmount,
    required this.refundableAmount,
    required this.refunds,
  });

  final String paymentStatus;
  final int originalAmount;
  final int refundedAmount;
  final int refundableAmount;
  final List<ReservationRefundItem> refunds;

  bool get hasPayment => originalAmount > 0 || paymentStatus.isNotEmpty;

  factory ReservationRefundInfo.fromJson({
    required Map<String, dynamic> payment,
    required Map<String, dynamic> summary,
    required List<dynamic> refunds,
  }) {
    return ReservationRefundInfo(
      paymentStatus: stringValue(
        summary,
        'status',
        stringValue(payment, 'status'),
      ),
      originalAmount: intValue(
        summary,
        'originalAmount',
        intValue(payment, 'amount'),
      ),
      refundedAmount: intValue(summary, 'refundedAmount'),
      refundableAmount: intValue(summary, 'refundableAmount'),
      refunds: refunds
          .whereType<Map<String, dynamic>>()
          .map(ReservationRefundItem.fromJson)
          .toList(),
    );
  }
}

class ReservationRefundItem {
  const ReservationRefundItem({
    required this.amount,
    required this.reason,
    required this.status,
    required this.requestedAt,
    required this.completedAt,
    required this.failureMessage,
  });

  final int amount;
  final String reason;
  final String status;
  final String requestedAt;
  final String completedAt;
  final String failureMessage;

  factory ReservationRefundItem.fromJson(Map<String, dynamic> json) {
    return ReservationRefundItem(
      amount: intValue(json, 'amount'),
      reason: stringValue(json, 'reason'),
      status: stringValue(json, 'status'),
      requestedAt: formatKoreanDateTime(stringValue(json, 'requestedAt')),
      completedAt: formatKoreanDateTime(stringValue(json, 'completedAt')),
      failureMessage: stringValue(json, 'failureMessage'),
    );
  }
}

enum ReservationDetailStatus {
  pendingApproval,
  confirmed,
  cancelRequested,
  canceled,
}

class ReservationProductInfo {
  const ReservationProductInfo({
    this.productId,
    this.productOptionId,
    required this.type,
    required this.duration,
    required this.price,
  });

  final int? productId;
  final int? productOptionId;
  final String type;
  final String duration;
  final String price;
}

class ReservationScheduleInfo {
  const ReservationScheduleInfo({required this.date, required this.time});

  final String date;
  final String time;
}

class ReservationCustomerInfo {
  const ReservationCustomerInfo({
    required this.name,
    required this.contactMethod,
    required this.consultationContact,
    required this.guideContact,
  });

  final String name;
  final String contactMethod;
  final String consultationContact;
  final String guideContact;
}
