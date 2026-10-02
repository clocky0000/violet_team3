import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

class SellerSignupApi {
  SellerSignupApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  String? _phoneNumber;
  bool _privacyAgreed = false;
  String? _otpCode;

  Future<void> requestVerificationCode({
    required String carrier,
    required String phoneNumber,
    required bool privacyAgreed,
  }) async {
    _phoneNumber = phoneNumber.trim();
    _privacyAgreed = privacyAgreed;

    await _client.postJson(
      '/api/auth/sellers/signup/otp',
      body: {'phoneNumber': _phoneNumber},
    );
  }

  Future<bool> verifyCode({required String code}) async {
    final trimmed = code.trim();
    _otpCode = trimmed;
    return RegExp(r'^\d{6}$').hasMatch(trimmed);
  }

  Future<bool> completeSignup({required String password}) async {
    if (!_isValidPreviewPassword(password)) {
      return false;
    }

    try {
      final response = await _client.postJson(
        '/api/auth/sellers/signup',
        body: {
          'phoneNumber': _phoneNumber,
          'otpCode': _otpCode,
          'password': password,
          'displayName': _displayName,
          'agreedTerms': true,
          'agreedPrivacy': _privacyAgreed,
        },
      );
      final accessToken = stringValue(response, 'accessToken');
      if (accessToken.isNotEmpty) {
        await _client.saveSellerSession(
          accessToken: accessToken,
          publicSlug: stringValue(response, 'publicSlug'),
        );
      }
      return accessToken.isNotEmpty;
    } on ApiException {
      rethrow;
    }
  }

  String get _displayName {
    final phone = _phoneNumber ?? '';
    if (phone.length >= 4) {
      return '셀러 ${phone.substring(phone.length - 4)}';
    }
    return '셀러';
  }

  bool _isValidPreviewPassword(String password) {
    return RegExp(
      r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,16}$',
    ).hasMatch(password);
  }
}
