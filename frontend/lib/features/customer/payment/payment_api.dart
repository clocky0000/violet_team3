import '../../../core/api/api_client.dart';

class PaymentApi {
  PaymentApi({ApiClient? client}) : _client = client ?? ApiClient();
  final ApiClient _client;
  Map<String, dynamic>? _session;

  Future<void> captureMock(int reservationId) async {
    final session = _session ??= await _client.postJson(
      '/api/payments/sessions',
      body: {'reservationId': reservationId},
    );
    if (session['paymentMode'] != 'mock' ||
        session['clientCheckoutRequired'] != false) {
      throw const ApiException('실결제 모드입니다. P3 결제창 연동 후 이용할 수 있습니다.');
    }
    final id = session['paymentId'] as int;
    await _client.saveCustomerReservationPaymentId(id);
    final result = await _client.postJson(
      '/api/payments/$id/capture',
      body: {'sessionId': session['sessionId']},
    );
    if (result['status'] != '결제완료') {
      throw ApiException('${result['outcomeMessage'] ?? '결제 승인 상태를 확인해 주세요.'}');
    }
  }
}
