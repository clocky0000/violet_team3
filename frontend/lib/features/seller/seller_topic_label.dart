import 'dart:async';
import 'package:http/http.dart' as http;
import '../../core/api/api_client.dart';

/// Resolve display text without changing the reservation's stored topic code.
Future<String> sellerTopicLabel(
  ApiClient client,
  Map<String, dynamic> reservation,
) async {
  final nested = reservation['preQuestionAnswers'];
  final answers = nested is Map<String, dynamic> ? nested : reservation;
  String text(Object? value) => value?.toString().trim() ?? '';
  final other = text(answers['topicOther']);
  if (other.isNotEmpty) return other;
  final label = text(answers['topicLabel']);
  if (label.isNotEmpty) return label;
  final code = text(answers['topicCode']);
  if (code.isEmpty) return '';
  // Legacy responses sometimes already contain the Korean display text.
  if (RegExp(r'[가-힣]').hasMatch(code)) return code;

  try {
    final products = await client
        .getList('/api/seller/me/products', authenticated: true)
        .timeout(const Duration(seconds: 10));
    final productId = text(reservation['productId']);
    final labels = <String>{};
    for (final product in products.whereType<Map<String, dynamic>>()) {
      if (productId.isNotEmpty && text(product['id']) != productId) continue;
      final topics = product['topics'];
      if (topics is! List) continue;
      for (final topic in topics.whereType<Map<String, dynamic>>()) {
        if (text(topic['topicCode'] ?? topic['code']) != code) continue;
        final name = text(topic['label']);
        if (name.isNotEmpty) labels.add(name);
      }
    }
    // Without a product ID, only use a label if all matches agree.
    if (labels.length == 1) return labels.single;
    if (labels.length > 1) return '주제 확인 불가';
  } on http.ClientException {
    // Preserve the detail view if the auxiliary request cannot connect.
  } on TimeoutException {
    // Do not leave the detail page waiting indefinitely for a label.
  } on ApiException {
    // A topic lookup failure must not hide the rest of the reservation.
  }
  return const {
        'LOVE': '연애운',
        'REUNION': '재회운',
        'PASS': '합격운',
        'ETC': '기타',
      }[code] ??
      '주제 확인 불가';
}
