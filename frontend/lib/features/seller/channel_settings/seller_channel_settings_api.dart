import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';
import '../../../core/assets/app_assets.dart';

enum SellerChannelType {
  instagram('인스타그램', AppAssets.socialInstagram),
  thread('스레드', AppAssets.socialThread),
  kakao('카카오채널', AppAssets.socialKakao),
  youtube('유튜브', AppAssets.socialYoutube),
  blog('네이버블로그', AppAssets.socialBlog);

  const SellerChannelType(this.label, this.assetPath);

  final String label;
  final String assetPath;
}

class SellerChannel {
  const SellerChannel({
    this.id,
    this.isRepresentative = false,
    required this.type,
    required this.displayName,
    required this.url,
  });

  final bool isRepresentative;
  final int? id;
  final SellerChannelType type;
  final String displayName;
  final String url;

  SellerChannel copyWith({
    bool? isRepresentative,
    int? id,
    SellerChannelType? type,
    String? displayName,
    String? url,
  }) {
    return SellerChannel(
      isRepresentative: isRepresentative ?? this.isRepresentative,
      id: id ?? this.id,
      type: type ?? this.type,
      displayName: displayName ?? this.displayName,
      url: url ?? this.url,
    );
  }
}

class SellerChannelSettingsApi {
  SellerChannelSettingsApi({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<SellerChannel>> fetchChannels() async {
    final response = await _client.getList(
      '/api/seller/me/channels',
      authenticated: true,
    );
    return response.whereType<Map<String, dynamic>>().map((json) {
      return SellerChannel(
        id: intValue(json, 'channelId'),
        isRepresentative: boolValue(json, 'representative'),
        type: _channelType(stringValue(json, 'channelType')),
        displayName: stringValue(json, 'channelLabel'),
        url: stringValue(json, 'channelUrl'),
      );
    }).toList();
  }

  Future<SellerChannel> saveChannel(
    SellerChannel channel, {
    required int displayOrder,
  }) async {
    final body = _channelToJson(channel, displayOrder: displayOrder);
    final response = channel.id == null || channel.id == 0
        ? await _client.postJson(
            '/api/seller/me/channels',
            authenticated: true,
            body: body,
          )
        : await _client.putJson(
            '/api/seller/me/channels/${channel.id}',
            authenticated: true,
            body: body,
          );
    return _channelFromJson(response, fallback: channel);
  }

  Future<void> deleteChannel(SellerChannel channel) async {
    final id = channel.id;
    if (id == null || id == 0) {
      return;
    }
    await _client.deleteJson(
      '/api/seller/me/channels/$id',
      authenticated: true,
    );
  }

  SellerChannelType _channelType(String value) {
    return switch (value) {
      '인스타그램' || 'INSTAGRAM' => SellerChannelType.instagram,
      '유튜브' || 'YOUTUBE' => SellerChannelType.youtube,
      '블로그' || '네이버블로그' || 'BLOG' => SellerChannelType.blog,
      '카카오채널' || '오픈채팅' || 'KAKAO' => SellerChannelType.kakao,
      _ => SellerChannelType.blog,
    };
  }

  SellerChannel _channelFromJson(
    Map<String, dynamic> json, {
    required SellerChannel fallback,
  }) {
    return SellerChannel(
      id: intValue(json, 'channelId', fallback.id ?? 0),
      isRepresentative: boolValue(json, 'representative'),
      type: _channelType(stringValue(json, 'channelType', fallback.type.label)),
      displayName: stringValue(json, 'channelLabel', fallback.displayName),
      url: stringValue(json, 'channelUrl', fallback.url),
    );
  }

  Map<String, dynamic> _channelToJson(
    SellerChannel channel, {
    required int displayOrder,
  }) {
    return {
      'channelType': channel.type.backendValue,
      'representative': channel.isRepresentative,
      'channelUrl': channel.url,
      'channelLabel': channel.displayName,
      'displayOrder': displayOrder,
      'active': true,
    };
  }
}

extension SellerChannelLabel on SellerChannel {
  String get listLabel {
    return switch (type) {
      SellerChannelType.kakao => displayName,
      _ => '${type.label} $displayName',
    };
  }
}

extension _SellerChannelTypeBackendValue on SellerChannelType {
  String get backendValue {
    return switch (this) {
      SellerChannelType.instagram => 'INSTAGRAM',
      SellerChannelType.thread => '기타',
      SellerChannelType.kakao => '카카오채널',
      SellerChannelType.youtube => 'YOUTUBE',
      SellerChannelType.blog => 'BLOG',
    };
  }
}
