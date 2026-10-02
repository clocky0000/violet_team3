import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

class SellerManagementProfile {
  const SellerManagementProfile({
    required this.name,
    required this.salesPageUrl,
  });

  final String name;
  final String salesPageUrl;
}

enum SellerManagementMenu {
  profile,
  channel,
  product,
  notice,
  availableTime,
  policy,
}

class SellerManagementSection {
  const SellerManagementSection({required this.title, required this.menus});

  final String title;
  final List<SellerManagementMenu> menus;
}

class SellerManagementApi {
  SellerManagementApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<SellerManagementProfile> fetchProfile() async {
    final json = await _client.getJson('/api/seller/me', authenticated: true);
    return _profileFromJson(json);
  }

  SellerManagementProfile _profileFromJson(Map<String, dynamic> json) {
    final slug = stringValue(json, 'publicSlug');
    return SellerManagementProfile(
      name: stringValue(json, 'displayName'),
      salesPageUrl: slug.isEmpty ? '공개 페이지 주소 미설정' : 'sellune.kr/$slug',
    );
  }

  Future<List<SellerManagementSection>> fetchSections() async {
    return sellerManagementSections;
  }
}

const sellerManagementSections = [
  SellerManagementSection(
    title: '판매 페이지 관리',
    menus: [
      SellerManagementMenu.profile,
      SellerManagementMenu.channel,
      SellerManagementMenu.product,
      SellerManagementMenu.notice,
    ],
  ),
  SellerManagementSection(
    title: '예약 운영 설정',
    menus: [SellerManagementMenu.availableTime, SellerManagementMenu.policy],
  ),
];

extension SellerManagementMenuLabel on SellerManagementMenu {
  String get label {
    return switch (this) {
      SellerManagementMenu.profile => '프로필 · 소개 설정',
      SellerManagementMenu.channel => '외부 채널 연결',
      SellerManagementMenu.product => '상담 상품 관리',
      SellerManagementMenu.notice => '공지 관리',
      SellerManagementMenu.availableTime => '예약 가능 시간 설정',
      SellerManagementMenu.policy => '예약 안내 및 정책',
    };
  }
}
