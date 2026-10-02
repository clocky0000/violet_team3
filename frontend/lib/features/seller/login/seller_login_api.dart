import '../../../core/api/api_client.dart';

class SellerLoginApi {
  SellerLoginApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<bool> login({
    required String phoneNumber,
    required String password,
    required bool autoLogin,
  }) async {
    if (phoneNumber.isEmpty && password.isEmpty) {
      if ((await _client.sellerAccessToken())?.isNotEmpty ?? false) return true;
      throw const ApiException('휴대폰 번호와 비밀번호를 입력해 주세요.');
    }
    final response = await _client.postJson(
      '/api/auth/sellers/login',
      body: {'phoneNumber': phoneNumber, 'password': password},
    );
    final accessToken = response['accessToken']?.toString();
    if (accessToken == null || accessToken.isEmpty) {
      throw const ApiException('로그인 응답에 토큰이 없습니다.');
    }
    await _client.saveSellerSession(
      accessToken: accessToken,
      publicSlug: response['publicSlug']?.toString(),
    );
    return true;
  }
}
