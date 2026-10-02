import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  static const _baseUrl = String.fromEnvironment(
    'SELLUNE_API_BASE_URL',
    defaultValue: 'http://43.201.80.37:8080',
  );
  static const _accessTokenKey = 'sellerAccessToken';
  static const _publicSlugKey = 'sellerPublicSlug';
  static const _reservationOrderCodeKey = 'reservationOrderCode';
  static const _reservationAccessTokenKey = 'reservationAccessToken';
  static const _reservationPaymentIdKey = 'reservationPaymentId';
  static const _reservationPreviewKey = 'reservationPreview';

  final http.Client _httpClient;

  Uri uri(String path, [Map<String, String?> query = const {}]) {
    final base = Uri.parse(_baseUrl);
    return base.replace(
      path:
          '${base.path.replaceFirst(RegExp(r'/+$'), '')}${path.startsWith('/') ? path : '/$path'}',
      queryParameters: {
        for (final entry in query.entries)
          if (entry.value != null && entry.value!.isNotEmpty)
            entry.key: entry.value,
      },
    );
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String?> query = const {},
    bool authenticated = false,
  }) async {
    final response = await _httpClient.get(
      uri(path, query),
      headers: await _headers(authenticated: authenticated, path: path),
    );
    return _decodeObject(response);
  }

  Future<List<dynamic>> getList(
    String path, {
    Map<String, String?> query = const {},
    bool authenticated = false,
  }) async {
    final response = await _httpClient.get(
      uri(path, query),
      headers: await _headers(authenticated: authenticated, path: path),
    );
    final decoded = _decode(response);
    if (decoded is List<dynamic>) {
      return decoded;
    }
    throw const ApiException('목록 응답 형식이 올바르지 않습니다.');
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, String?> query = const {},
    Object? body = const {},
    bool authenticated = false,
  }) async {
    final response = await _httpClient.post(
      uri(path, query),
      headers: await _headers(authenticated: authenticated, path: path),
      body: jsonEncode(body),
    );
    return _decodeObject(response);
  }

  Future<Map<String, dynamic>> putJson(
    String path, {
    Map<String, String?> query = const {},
    Object? body = const {},
    bool authenticated = false,
  }) async {
    final response = await _httpClient.put(
      uri(path, query),
      headers: await _headers(authenticated: authenticated, path: path),
      body: jsonEncode(body),
    );
    return _decodeObject(response);
  }

  Future<List<dynamic>> putList(
    String path, {
    Object? body = const {},
    bool authenticated = false,
  }) async {
    final response = await _httpClient.put(
      uri(path),
      headers: await _headers(authenticated: authenticated, path: path),
      body: jsonEncode(body),
    );
    final decoded = _decode(response);
    if (decoded is List<dynamic>) return decoded;
    throw const ApiException('목록 응답 형식이 올바르지 않습니다.');
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Map<String, String?> query = const {},
    Object? body = const {},
    bool authenticated = false,
  }) async {
    final response = await _httpClient.patch(
      uri(path, query),
      headers: await _headers(authenticated: authenticated, path: path),
      body: jsonEncode(body),
    );
    return _decodeObject(response);
  }

  Future<Map<String, dynamic>> postMultipartBytes(
    String path, {
    required String fieldName,
    required String filename,
    required List<int> bytes,
    bool authenticated = false,
  }) async {
    final request = http.MultipartRequest('POST', uri(path));
    if (authenticated) {
      final token = await sellerAccessToken();
      if (token == null || token.isEmpty) {
        throw const ApiException('로그인이 필요합니다.', statusCode: 401);
      }
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.files.add(
      http.MultipartFile.fromBytes(fieldName, bytes, filename: filename),
    );

    final streamed = await _httpClient.send(request);
    final response = await http.Response.fromStream(streamed);
    return _decodeObject(response);
  }

  Future<void> deleteJson(
    String path, {
    Map<String, String?> query = const {},
    bool authenticated = false,
  }) async {
    final response = await _httpClient.delete(
      uri(path, query),
      headers: await _headers(authenticated: authenticated, path: path),
    );
    _decode(response);
  }

  Future<void> saveSellerSession({
    required String accessToken,
    String? publicSlug,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, accessToken);
    if (publicSlug != null && publicSlug.isNotEmpty) {
      await prefs.setString(_publicSlugKey, publicSlug);
    }
  }

  Future<String?> sellerAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  Future<String?> sellerPublicSlug() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_publicSlugKey);
  }

  Future<void> saveCustomerReservationSession({
    required String orderCode,
    required String accessToken,
    int? paymentId,
    String? publicUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_reservationPaymentIdKey);
    await prefs.remove(_reservationPreviewKey);
    await prefs.setString(_reservationOrderCodeKey, orderCode);
    await prefs.setString(_reservationAccessTokenKey, accessToken);
    if (publicUrl != null) {
      await prefs.setString('reservationPublicUrl', publicUrl);
    }
    if (paymentId != null && paymentId > 0) {
      await prefs.setInt(_reservationPaymentIdKey, paymentId);
    }
  }

  Future<void> saveCustomerReservationPaymentId(int paymentId) async {
    if (paymentId <= 0) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_reservationPaymentIdKey, paymentId);
  }

  Future<void> saveCustomerReservationPreview(
    Map<String, dynamic> preview,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_reservationPreviewKey, jsonEncode(preview));
  }

  Future<String?> reservationOrderCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_reservationOrderCodeKey);
  }

  Future<String?> reservationAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_reservationAccessTokenKey);
  }

  Future<int?> reservationPaymentId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_reservationPaymentIdKey);
  }

  Future<Map<String, dynamic>?> reservationPreview() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_reservationPreviewKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, String>> _headers({
    required bool authenticated,
    String? path,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (path?.startsWith('/api/payments/') ?? false) {
      final token = await reservationAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['X-Reservation-Token'] = token;
      }
    }
    if (authenticated) {
      final token = await sellerAccessToken();
      if (token == null || token.isEmpty) {
        throw const ApiException('로그인이 필요합니다.', statusCode: 401);
      }
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    final decoded = _decode(response);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw const ApiException('응답 형식이 올바르지 않습니다.');
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      var message = '요청을 처리하지 못했습니다.';
      if (response.body.isNotEmpty) {
        try {
          final decoded = jsonDecode(utf8.decode(response.bodyBytes));
          if (decoded is Map<String, dynamic> && decoded['message'] is String) {
            message = decoded['message'] as String;
          }
        } catch (_) {
          message = utf8.decode(response.bodyBytes);
        }
      }
      throw ApiException(message, statusCode: response.statusCode);
    }
    if (response.bodyBytes.isEmpty) {
      return <String, dynamic>{};
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}
