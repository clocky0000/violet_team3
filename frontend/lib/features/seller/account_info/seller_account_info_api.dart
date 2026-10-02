import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

class SellerAccountInfo {
  const SellerAccountInfo({
    required this.phoneNumber,
    required this.joinedDate,
  });

  final String phoneNumber;
  final String joinedDate;
}

class SellerAccountInfoApi {
  SellerAccountInfoApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<SellerAccountInfo> fetchAccountInfo() async {
    final json = await _client.getJson(
      '/api/seller/me/account',
      authenticated: true,
    );
    return SellerAccountInfo(
      phoneNumber: stringValue(json, 'phoneNumber'),
      joinedDate: _formatJoinedDate(stringValue(json, 'joinedAt')),
    );
  }

  Future<void> requestPhoneChange(String newPhone) async {
    await _client.postJson(
      '/api/seller/me/account/phone-change/request',
      authenticated: true,
      body: {'newPhone': newPhone},
    );
  }

  Future<SellerAccountInfo> verifyPhoneChange({
    required String newPhone,
    required String code,
  }) async {
    final json = await _client.postJson(
      '/api/seller/me/account/phone-change/verify',
      authenticated: true,
      body: {'newPhone': newPhone, 'code': code},
    );
    return SellerAccountInfo(
      phoneNumber: stringValue(json, 'phoneNumber'),
      joinedDate: _formatJoinedDate(stringValue(json, 'joinedAt')),
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _client.putJson(
      '/api/seller/me/account/password',
      authenticated: true,
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
  }

  String _formatJoinedDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) {
      if (value.isEmpty) {
        return value;
      }
      return value.endsWith('.') ? value : '$value.';
    }
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}.';
  }
}
