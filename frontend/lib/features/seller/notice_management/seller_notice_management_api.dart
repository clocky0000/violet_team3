import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

class SellerNotice {
  const SellerNotice({this.id, required this.title, required this.content});

  final int? id;
  final String title;
  final String content;

  SellerNotice copyWith({int? id, String? title, String? content}) {
    return SellerNotice(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
    );
  }
}

class SellerNoticeManagementApi {
  SellerNoticeManagementApi({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<SellerNotice>> fetchNotices() async {
    try {
      final response = await _client.getList(
        '/api/seller/me/notices',
        authenticated: true,
      );
      return response.whereType<Map<String, dynamic>>().map((json) {
        return SellerNotice(
          id: intValue(json, 'noticeId'),
          title: stringValue(json, 'title'),
          content: stringValue(json, 'content'),
        );
      }).toList();
    } catch (_) {
      return const <SellerNotice>[];
    }
  }

  Future<SellerNotice> saveNotice(SellerNotice notice) async {
    final body = {'title': notice.title, 'content': notice.content};
    final response = notice.id == null || notice.id == 0
        ? await _client.postJson(
            '/api/seller/me/notices',
            authenticated: true,
            body: body,
          )
        : await _client.putJson(
            '/api/seller/me/notices/${notice.id}',
            authenticated: true,
            body: body,
          );
    return SellerNotice(
      id: intValue(response, 'noticeId', notice.id ?? 0),
      title: stringValue(response, 'title', notice.title),
      content: stringValue(response, 'content', notice.content),
    );
  }

  Future<void> deleteNotice(SellerNotice notice) async {
    final id = notice.id;
    if (id == null || id == 0) {
      return;
    }
    await _client.deleteJson('/api/seller/me/notices/$id', authenticated: true);
  }
}
