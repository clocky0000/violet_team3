import '../../core/api/api_client.dart';
import '../../core/api/api_utils.dart';
import '../../core/platform/external_link_launcher.dart';

class ReaderNotice {
  const ReaderNotice({required this.title, required this.body});

  final String title;
  final String body;
}

class ReaderChannel {
  const ReaderChannel({
    required this.type,
    required this.label,
    required this.url,
    this.representative = false,
  });

  final ReaderChannelType type;
  final String label;
  final Uri url;
  final bool representative;
}

enum ReaderChannelType { instagram, kakao }

class ReaderProfile {
  const ReaderProfile({
    required this.displayName,
    required this.profileIntro,
    required this.profileImageUrl,
    required this.tags,
  });

  final String displayName;
  final String profileIntro;
  final String profileImageUrl;
  final List<String> tags;
}

class TarotProduct {
  const TarotProduct({
    required this.title,
    required this.price,
    required this.description,
  });

  final String title;
  final String price;
  final String description;
}

class CustomerApi {
  CustomerApi({ApiClient? client}) : _client = client ?? ApiClient();

  static const _sellerKey = String.fromEnvironment(
    'SELLUNE_PUBLIC_SELLER_KEY',
    defaultValue: 'dev-seller',
  );

  final ApiClient _client;
  Map<String, dynamic>? _sellerPage;

  Future<ReaderProfile> fetchProfile() async {
    final page = await _fetchSellerPage();
    final tags = page['tags'];
    return ReaderProfile(
      displayName: stringValue(page, 'displayName'),
      profileIntro: stringValue(page, 'profileIntro'),
      profileImageUrl: stringValue(page, 'profileImageUrl'),
      tags: tags is List
          ? tags
                .map((tag) => tag.toString())
                .where((tag) => tag.isNotEmpty)
                .toList()
          : const <String>[],
    );
  }

  Future<List<ReaderNotice>> fetchNotices() async {
    final page = await _fetchSellerPage();
    final notices = page['notices'];
    if (notices is! List) {
      return const <ReaderNotice>[];
    }
    return notices.whereType<Map<String, dynamic>>().map((json) {
      return ReaderNotice(
        title: stringValue(json, 'title'),
        body: stringValue(json, 'content'),
      );
    }).toList();
  }

  Future<List<ReaderChannel>> fetchChannels() async {
    final page = await _fetchSellerPage();
    final channels = page['channels'];
    if (channels is! List) {
      return const <ReaderChannel>[];
    }
    return channels.whereType<Map<String, dynamic>>().map((json) {
      final url = stringValue(json, 'url', stringValue(json, 'channelUrl'));
      return ReaderChannel(
        representative: boolValue(json, 'representative'),
        type: _channelType(
          stringValue(json, 'type', stringValue(json, 'channelType')),
        ),
        label: stringValue(json, 'label', stringValue(json, 'channelLabel')),
        url: Uri.tryParse(url) ?? Uri(),
      );
    }).toList();
  }

  Future<List<TarotProduct>> fetchTarotProducts() async {
    final page = await _fetchSellerPage();
    final products = page['products'];
    if (products is! List) {
      return const <TarotProduct>[];
    }
    return products.whereType<Map<String, dynamic>>().map((json) {
      final options = json['options'];
      final optionLabels = options is List
          ? options
                .whereType<Map<String, dynamic>>()
                .map((option) => '${intValue(option, 'durationMin')}분')
                .join(' / ')
          : '';
      return TarotProduct(
        title: stringValue(json, 'name', '${stringValue(json, 'type')} 타로'),
        price:
            '${intValue(json, 'unitPrice').toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (match) => '${match[1]},')}원~',
        description: stringValue(json, 'type') == '질문제'
            ? '1질문'
            : optionLabels.isEmpty
            ? stringValue(json, 'description')
            : optionLabels,
      );
    }).toList();
  }

  Future<void> openChannel(ReaderChannel channel) {
    return openExternalLink(channel.url);
  }

  Future<Map<String, dynamic>> _fetchSellerPage() async {
    final cached = _sellerPage;
    if (cached != null) {
      return cached;
    }
    final page = await _client.getJson('/api/public/sellers/$_sellerKey/page');
    _sellerPage = page;
    return page;
  }

  ReaderChannelType _channelType(String type) {
    return switch (type) {
      '인스타그램' || 'INSTAGRAM' => ReaderChannelType.instagram,
      _ => ReaderChannelType.kakao,
    };
  }
}
