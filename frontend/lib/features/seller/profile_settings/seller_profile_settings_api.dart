import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

class SellerProfileSettingsData {
  const SellerProfileSettingsData({
    required this.profileImagePath,
    required this.namePlaceholder,
    required this.introPlaceholder,
    required this.summaryFirstPlaceholder,
    required this.summarySecondPlaceholder,
    this.name = '',
    this.intro = '',
    this.summaryFirst = '',
    this.summarySecond = '',
    this.publicSlug = '',
  });

  final String profileImagePath;
  final String namePlaceholder;
  final String introPlaceholder;
  final String summaryFirstPlaceholder;
  final String summarySecondPlaceholder;
  final String name;
  final String intro;
  final String summaryFirst;
  final String summarySecond;
  final String publicSlug;

  SellerProfileSettingsData copyWith({String? profileImagePath}) {
    return SellerProfileSettingsData(
      profileImagePath: profileImagePath ?? this.profileImagePath,
      namePlaceholder: namePlaceholder,
      introPlaceholder: introPlaceholder,
      summaryFirstPlaceholder: summaryFirstPlaceholder,
      summarySecondPlaceholder: summarySecondPlaceholder,
      name: name,
      intro: intro,
      summaryFirst: summaryFirst,
      summarySecond: summarySecond,
      publicSlug: publicSlug,
    );
  }
}

class SellerProfileSettingsApi {
  SellerProfileSettingsApi({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<SellerProfileSettingsData> fetchProfileSettings() async {
    final json = await _client.getJson('/api/seller/me', authenticated: true);
    final tags = (json['tags'] is List ? json['tags'] as List : const [])
        .map((tag) => tag.toString())
        .toList();
    return SellerProfileSettingsData(
      profileImagePath: stringValue(
        json,
        'profileImageUrl',
        'assets/images/default_profile.png',
      ),
      namePlaceholder: '닉네임 또는 이름',
      introPlaceholder: '예) 재회 · 속마음 · 연애 전문 타로 상담',
      summaryFirstPlaceholder: '예) 재회 상담 전문',
      summarySecondPlaceholder: '예) 공감 중심 리딩',
      name: stringValue(json, 'displayName'),
      intro: stringValue(json, 'profileIntro'),
      summaryFirst: tags.elementAtOrNull(0) ?? '',
      summarySecond: tags.elementAtOrNull(1) ?? '',
      publicSlug: stringValue(json, 'publicSlug'),
    );
  }

  Future<void> saveProfile({
    required String displayName,
    required String profileIntro,
    required String summaryFirst,
    required String summarySecond,
    required String profileImageUrl,
    required String publicSlug,
  }) async {
    await _client.putJson(
      '/api/seller/me/profile',
      authenticated: true,
      body: {
        'displayName': displayName,
        'profileIntro': profileIntro,
        'profileImageUrl': profileImageUrl.startsWith('http')
            ? profileImageUrl
            : null,
        'publicSlug': publicSlug,
        'tags': [
          if (summaryFirst.trim().isNotEmpty) summaryFirst.trim(),
          if (summarySecond.trim().isNotEmpty) summarySecond.trim(),
        ],
      },
    );
  }

  Future<String> uploadProfileImage({
    required String filename,
    required List<int> bytes,
  }) async {
    final response = await _client.postMultipartBytes(
      '/api/seller/me/profile/image',
      authenticated: true,
      fieldName: 'file',
      filename: filename,
      bytes: bytes,
    );
    return stringValue(response, 'profileImageUrl');
  }
}
