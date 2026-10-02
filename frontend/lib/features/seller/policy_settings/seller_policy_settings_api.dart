import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

class SellerReservationPolicySettings {
  const SellerReservationPolicySettings({
    required this.reservationNotice,
    required this.cancelRefundPolicy,
  });

  final String reservationNotice;
  final String cancelRefundPolicy;
}

class SellerPolicySettingsApi {
  SellerPolicySettingsApi({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<SellerReservationPolicySettings> fetchSettings() async {
    final json = await _client.getJson('/api/seller/me', authenticated: true);
    return SellerReservationPolicySettings(
      reservationNotice: stringValue(json, 'bookingNotice'),
      cancelRefundPolicy: stringValue(json, 'cancelPolicy'),
    );
  }

  Future<void> saveSettings(SellerReservationPolicySettings settings) async {
    await _client.putJson(
      '/api/seller/me/policy',
      authenticated: true,
      body: {
        'bookingNotice': settings.reservationNotice,
        'cancelPolicy': settings.cancelRefundPolicy,
      },
    );
  }
}
