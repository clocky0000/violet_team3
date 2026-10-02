import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

enum SellerProductType {
  time(title: '시간제', description: '정해진 시간 동안 실시간으로 상담하는 상품이에요.'),
  question(title: '질문제', description: '질문 개수에 따라 결제하고 답변을 받는 상품이에요.');

  const SellerProductType({required this.title, required this.description});

  final String title;
  final String description;
}

class SellerProductOption {
  const SellerProductOption({
    this.id,
    this.minutes,
    this.maxQuestionCount,
    required this.price,
    this.description = '',
  });

  final int? id;
  final int? minutes;
  final int? maxQuestionCount;
  final String price;
  final String description;
}

class SellerConsultProduct {
  const SellerConsultProduct({
    this.id,
    required this.type,
    required this.options,
    this.name = '',
    this.description = '',
    this.isSelling = true,
    this.subjectEnabled = true,
    this.currentSituationEnabled = true,
    this.topics = const [],
    this.questions = const [],
  });

  final int? id;
  final SellerProductType type;
  final List<SellerProductOption> options;
  final String name;
  final String description;
  final bool isSelling;
  final bool subjectEnabled;
  final bool currentSituationEnabled;
  final List<String> topics;
  final List<String> questions;

  SellerConsultProduct copyWith({
    int? id,
    SellerProductType? type,
    List<SellerProductOption>? options,
    String? name,
    String? description,
    bool? isSelling,
    bool? subjectEnabled,
    bool? currentSituationEnabled,
    List<String>? topics,
    List<String>? questions,
  }) {
    return SellerConsultProduct(
      id: id ?? this.id,
      type: type ?? this.type,
      options: options ?? this.options,
      name: name ?? this.name,
      description: description ?? this.description,
      isSelling: isSelling ?? this.isSelling,
      subjectEnabled: subjectEnabled ?? this.subjectEnabled,
      currentSituationEnabled:
          currentSituationEnabled ?? this.currentSituationEnabled,
      topics: topics ?? this.topics,
      questions: questions ?? this.questions,
    );
  }
}

class SellerProductManagementApi {
  SellerProductManagementApi({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<SellerConsultProduct>> fetchProducts() async {
    final response = await _client.getList(
      '/api/seller/me/products',
      authenticated: true,
    );
    return response
        .whereType<Map<String, dynamic>>()
        .map(_productFromJson)
        .toList();
  }

  Future<List<int>> fetchTimeOptionMinutes() async {
    return const [15, 30, 60];
  }

  Future<SellerConsultProduct> saveProduct(SellerConsultProduct product) async {
    final response = product.id == null || product.id == 0
        ? await _client.postJson(
            '/api/seller/me/products',
            authenticated: true,
            body: _productToJson(product),
          )
        : await _client.putJson(
            '/api/seller/me/products/${product.id}',
            authenticated: true,
            body: _productToJson(product),
          );
    return _productFromJson(response);
  }

  Future<SellerConsultProduct> setProductActive(
    SellerConsultProduct product,
    bool active,
  ) async {
    final id = product.id;
    if (id == null || id == 0) {
      return product.copyWith(isSelling: active);
    }
    final response = await _client.patchJson(
      '/api/seller/me/products/$id/activation',
      authenticated: true,
      body: {'active': active},
    );
    return _productFromJson(response);
  }

  Future<void> deleteProduct(SellerConsultProduct product) async {
    final id = product.id;
    if (id == null || id == 0) {
      return;
    }
    await _client.deleteJson(
      '/api/seller/me/products/$id',
      authenticated: true,
    );
  }

  SellerConsultProduct _productFromJson(Map<String, dynamic> json) {
    final productType = stringValue(
      json,
      'productType',
      stringValue(json, 'type'),
    );
    final type = _isQuestionType(productType)
        ? SellerProductType.question
        : SellerProductType.time;
    final options =
        (json['options'] is List ? json['options'] as List : const [])
            .whereType<Map<String, dynamic>>()
            .where((option) => boolValue(option, 'active', true))
            .map((option) {
              return SellerProductOption(
                id: intValue(option, 'id'),
                minutes: option['durationMin'] == null
                    ? null
                    : intValue(option, 'durationMin'),
                price: intValue(option, 'unitPrice').toString(),
                description: stringValue(option, 'description'),
              );
            })
            .toList();
    return SellerConsultProduct(
      id: intValue(json, 'productId'),
      type: type,
      name: stringValue(json, 'name'),
      description: stringValue(json, 'description'),
      isSelling: boolValue(json, 'active', true),
      subjectEnabled: boolValue(json, 'subjectEnabled', true),
      currentSituationEnabled: boolValue(json, 'currentSituationEnabled', true),
      topics: _topics(json['topics']),
      questions: _questions(json['questions']),
      options: options.isNotEmpty
          ? options
          : [
              SellerProductOption(
                minutes: json['durationMin'] == null
                    ? null
                    : intValue(json, 'durationMin'),
                maxQuestionCount: json['maxQuestionCount'] == null
                    ? null
                    : intValue(json, 'maxQuestionCount'),
                price: intValue(json, 'unitPrice').toString(),
                description: stringValue(json, 'description'),
              ),
            ],
    );
  }

  Map<String, dynamic> _productToJson(SellerConsultProduct product) {
    final isTime = product.type == SellerProductType.time;
    final firstOption = product.options.firstOrNull;
    return {
      'productType': product.type.title,
      'name': product.name.isEmpty ? '${product.type.title} 상담' : product.name,
      'unitPrice': int.tryParse(firstOption?.price ?? '') ?? 0,
      'durationMin': isTime ? firstOption?.minutes : null,
      'description': product.description,
      'maxQuestionCount': isTime ? 0 : firstOption?.maxQuestionCount,
      'active': product.isSelling,
      'options': isTime
          ? product.options.indexed.map((entry) {
              final (index, option) = entry;
              return {
                'id': option.id,
                'durationMin': option.minutes,
                'unitPrice': int.tryParse(option.price) ?? 0,
                'description': option.description,
                'displayOrder': index + 1,
                'active': true,
              };
            }).toList()
          : [],
      'questions': product.questions.indexed.map((entry) {
        final (index, question) = entry;
        return {
          'questionText': question,
          'required': false,
          'displayOrder': index + 1,
          'active': true,
        };
      }).toList(),
      'subjectEnabled': product.subjectEnabled,
      'currentSituationEnabled': product.currentSituationEnabled,
      'topics': product.subjectEnabled
          ? (product.topics.isEmpty ? const ['기타'] : product.topics).indexed
                .map((entry) {
                  final (index, topic) = entry;
                  return {
                    'topicCode': index == 0 ? 'LOVE' : 'TOPIC_${index + 1}',
                    'label': topic,
                    'displayOrder': index + 1,
                    'active': true,
                  };
                })
                .toList()
          : [],
    };
  }

  List<String> _topics(Object? value) {
    if (value is! List) {
      return const [];
    }
    return value
        .whereType<Map<String, dynamic>>()
        .map((json) => stringValue(json, 'label'))
        .where((label) => label.isNotEmpty)
        .toList();
  }

  List<String> _questions(Object? value) {
    if (value is! List) {
      return const [];
    }
    return value
        .whereType<Map<String, dynamic>>()
        .map(
          (json) =>
              stringValue(json, 'questionText', stringValue(json, 'text')),
        )
        .where((question) => question.isNotEmpty)
        .toList();
  }

  bool _isQuestionType(String value) {
    return value.contains('질문') ||
        value == 'QUESTION' ||
        value == 'QUESTION_BASED';
  }
}
