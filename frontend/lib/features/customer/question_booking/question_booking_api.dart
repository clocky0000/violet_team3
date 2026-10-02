import '../../../core/formatters/phone_number_formatter.dart';
import '../booking_pre_questions.dart';
import '../booking_topic.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

class QuestionBookingConfig {
  const QuestionBookingConfig({
    required this.pricePerQuestion,
    required this.maxQuestionCount,
    this.productId,
    this.topics = const [],
    this.preQuestions = const [],
    this.currentSituationEnabled = true,
  });

  final int pricePerQuestion;
  final int maxQuestionCount;
  final int? productId;
  final List<BookingTopic> topics;
  final List<BookingPreQuestion> preQuestions;
  final bool currentSituationEnabled;
}

class QuestionBookingDateOption {
  const QuestionBookingDateOption({
    required this.weekday,
    required this.day,
    this.label,
    this.date,
    this.available = false,
  });

  final String weekday;
  final String day;
  final String? label;
  final DateTime? date;
  final bool available;
}

class QuestionBookingApi {
  QuestionBookingApi({ApiClient? client}) : _client = client ?? ApiClient();

  static const sellerKey = String.fromEnvironment(
    'SELLUNE_PUBLIC_SELLER_KEY',
    defaultValue: 'dev-seller',
  );

  final ApiClient _client;
  Map<String, dynamic>? _sellerPage;

  String? get sellerName {
    final name = _sellerPage?['displayName'];
    return name is String && name.trim().isNotEmpty ? name.trim() : null;
  }

  Future<QuestionBookingConfig> fetchConfig() async {
    final product = (await _productsByType('질문제')).firstOrNull;
    if (product == null) {
      throw const ApiException('질문제 상품을 찾을 수 없습니다.');
    }
    return QuestionBookingConfig(
      productId: intValue(product, 'id'),
      topics: BookingTopic.fromProduct(product),
      preQuestions: BookingPreQuestion.fromProduct(product),
      currentSituationEnabled: product['currentSituationEnabled'] == true,
      pricePerQuestion: intValue(product, 'unitPrice'),
      maxQuestionCount: intValue(product, 'maxQuestionCount'),
    );
  }

  Future<List<QuestionBookingDateOption>> fetchDateOptions() async {
    final today = DateTime.now();
    final config = await fetchConfig();
    final response = await _client.getList(
      '/api/public/sellers/$sellerKey/available-dates',
      query: {
        'productId': config.productId.toString(),
        'from': _dateQuery(today),
        'to': _dateQuery(today.add(const Duration(days: 6))),
      },
    );
    final availability = {
      for (final item in response.whereType<Map<String, dynamic>>())
        stringValue(item, 'date'): boolValue(item, 'available'),
    };
    return List.generate(7, (index) {
      final date = DateTime(today.year, today.month, today.day + index);
      return QuestionBookingDateOption(
        weekday: index == 0 ? '오늘' : weekdayLabel(date),
        day: date.day.toString(),
        date: date,
        available: availability[_dateQuery(date)] == true,
      );
    });
  }

  Future<Map<String, dynamic>> createReservation({
    required QuestionBookingConfig config,
    required int questionCount,
    required QuestionBookingDateOption date,
    required String topicCode,
    required String customerName,
    required String contactValue,
    required String notifyPhone,
    required String currentSituation,
    required String topicOther,
    required List<String> questions,
    required bool agreedTerms,
    required bool agreedPrivacy,
    List<Map<String, dynamic>> preQuestionAnswers = const [],
    String? displayDate,
  }) async {
    final reservation = await _client.postJson(
      '/api/public/sellers/$sellerKey/reservations',
      body: {
        'productId': config.productId,
        'productOptionId': null,
        'customerName': customerName.trim(),
        'contactMethod': '카톡',
        'contactValue': contactValue.trim(),
        'notifyPhone': formatPhoneNumber(notifyPhone),
        'reservedDate': _dateQuery(date.date ?? DateTime.now()),
        'reservedTime': null,
        'durationMin': null,
        'questionCount': questionCount,
        'questionContents': [
          for (var index = 1; index <= questionCount; index++)
            {
              'no': index,
              'content': questions.elementAtOrNull(index - 1)?.trim() ?? '',
            },
        ],
        'topicCode': topicCode,
        'topicOther':
            config.topics.any(
              (topic) => topic.code == topicCode && topic.isOther,
            )
            ? (topicOther.isEmpty ? '기타' : topicOther)
            : null,
        'currentSituation': currentSituation.trim(),
        'preQuestionAnswers': preQuestionAnswers,
        'customerMemo': null,
        'agreedTerms': agreedTerms,
        'agreedPrivacy': agreedPrivacy,
      },
    );
    await _client.saveCustomerReservationSession(
      orderCode: stringValue(reservation, 'orderCode'),
      accessToken: stringValue(reservation, 'accessToken'),
      publicUrl: stringValue(reservation, 'publicUrl'),
    );
    return reservation;
  }

  Future<void> saveReservationPreview({
    required QuestionBookingConfig config,
    required int questionCount,
    required QuestionBookingDateOption date,
    required String customerName,
    required String contactValue,
    required String notifyPhone,
    String? displayDate,
  }) async {
    try {
      await _client.saveCustomerReservationPreview({
        'status': '예약확정',
        'productType': '질문제',
        'questionCount': questionCount,
        'unitPrice': config.pricePerQuestion * questionCount,
        'date': _dateQuery(date.date ?? DateTime.now()),
        'time': null,
        'displayDate': displayDate,
        'displayTime': '',
        'customerName': customerName.trim(),
        'contactMethod': '카톡',
        'contactValue': contactValue.trim(),
        'notifyPhone': formatPhoneNumber(notifyPhone),
      });
    } catch (_) {
      // Preview persistence should not block the booking preview flow.
    }
  }

  Future<List<Map<String, dynamic>>> _productsByType(String type) async {
    final page = await _fetchSellerPage();
    final products = page['products'];
    if (products is! List) return const [];
    return products
        .whereType<Map<String, dynamic>>()
        .where((json) => stringValue(json, 'type') == type)
        .toList();
  }

  Future<Map<String, dynamic>> _fetchSellerPage() async {
    final cached = _sellerPage;
    if (cached != null) return cached;
    final page = await _client.getJson('/api/public/sellers/$sellerKey/page');
    _sellerPage = page;
    return page;
  }

  String _dateQuery(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
}
