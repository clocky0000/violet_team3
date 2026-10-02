import '../../../core/formatters/phone_number_formatter.dart';
import '../booking_pre_questions.dart';
import '../booking_topic.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

class TimeBookingOption {
  const TimeBookingOption({
    required this.title,
    required this.price,
    required this.description,
    this.productId,
    this.productOptionId,
    this.durationMinutes = 30,
    this.unitPrice = 30000,
  });

  final String title;
  final String price;
  final String description;
  final int? productId;
  final int? productOptionId;
  final int durationMinutes;
  final int unitPrice;
}

class BookingDateOption {
  const BookingDateOption({
    required this.weekday,
    required this.day,
    this.label,
    this.date,
    this.available = true,
  });

  final String weekday;
  final String day;
  final String? label;
  final DateTime? date;
  final bool available;
}

class BookingTimeSlot {
  const BookingTimeSlot({
    required this.label,
    required this.available,
    this.startsAt,
    this.endsAt,
  });
  final DateTime? startsAt;
  final DateTime? endsAt;
  String get displayRange {
    if (startsAt == null || endsAt == null) return label;
    String clock(DateTime d) =>
        '${d.hour}시 ${d.minute.toString().padLeft(2, '0')}분';
    final next = startsAt!.day != endsAt!.day ? '다음 날 ' : '';
    return '${clock(startsAt!)} - $next${clock(endsAt!)}';
  }

  final String label;
  final bool available;
}

enum BookingContactMethod { call, kakao }

typedef BookingSubject = BookingTopic;

class BookingInfoFormConfig {
  const BookingInfoFormConfig({
    required this.availableContactMethods,
    required this.availableSubjects,
    this.preQuestions = const [],
    this.currentSituationEnabled = true,
  });

  final List<BookingContactMethod> availableContactMethods;
  final List<BookingSubject> availableSubjects;
  final List<BookingPreQuestion> preQuestions;
  final bool currentSituationEnabled;
}

class TimeBookingApi {
  TimeBookingApi({ApiClient? client}) : _client = client ?? ApiClient();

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

  Future<List<TimeBookingOption>> fetchTimeOptions() async {
    final products = await _productsByType('시간제');
    final product = products.firstOrNull;
    if (product == null) return const <TimeBookingOption>[];

    final options = product['options'];
    if (options is List && options.isNotEmpty) {
      return options.whereType<Map<String, dynamic>>().map((option) {
        final duration = intValue(option, 'durationMin', 30);
        final price = intValue(
          option,
          'unitPrice',
          intValue(product, 'unitPrice'),
        );
        return TimeBookingOption(
          productId: intValue(product, 'id'),
          productOptionId: intValue(option, 'id'),
          durationMinutes: duration,
          unitPrice: price,
          title: '$duration분 상담',
          price: _formatPrice(price),
          description: stringValue(
            option,
            'description',
            stringValue(product, 'description'),
          ),
        );
      }).toList();
    }

    final duration = intValue(product, 'durationMin', 30);
    final price = intValue(product, 'unitPrice', 30000);
    return [
      TimeBookingOption(
        productId: intValue(product, 'id'),
        durationMinutes: duration,
        unitPrice: price,
        title: '$duration분 상담',
        price: _formatPrice(price),
        description: stringValue(product, 'description'),
      ),
    ];
  }

  Future<List<BookingDateOption>> fetchDateOptions() async {
    final today = DateTime.now();
    final options = await fetchTimeOptions();
    if (options.isEmpty) return [];
    // The available-dates endpoint is question-only. Time bookings use slots.
    return Future.wait(
      List.generate(7, (index) async {
        final date = DateTime(today.year, today.month, today.day + index);
        final candidate = BookingDateOption(
          weekday: index == 0 ? '오늘' : weekdayLabel(date),
          day: date.day.toString(),
          date: date,
        );
        final slots = await Future.wait(
          options.map(
            (option) => fetchTimeSlots(option: option, date: candidate),
          ),
        );
        return BookingDateOption(
          weekday: candidate.weekday,
          day: candidate.day,
          date: date,
          available: slots.any((items) => items.any((slot) => slot.available)),
        );
      }),
    );
  }

  Future<List<BookingTimeSlot>> fetchTimeSlots({
    TimeBookingOption? option,
    BookingDateOption? date,
  }) async {
    if (date != null && !date.available) return [];
    final selectedOption = option ?? (await fetchTimeOptions()).firstOrNull;
    final selectedDate = date?.date ?? DateTime.now();
    if (selectedOption?.productId == null) return const <BookingTimeSlot>[];

    final response = await _client.getList(
      '/api/public/sellers/$sellerKey/availability',
      query: {
        'productId': selectedOption!.productId.toString(),
        'productOptionId': selectedOption.productOptionId?.toString(),
        'date': _dateQuery(selectedDate),
      },
    );
    return response
        .whereType<Map<String, dynamic>>()
        .map((json) {
          return BookingTimeSlot(
            label: stringValue(json, 'time').substring(0, 5),
            startsAt:
                DateTime.tryParse(stringValue(json, 'startsAt')) ??
                DateTime.tryParse('${json['date']}T${json['time']}'),
            endsAt:
                DateTime.tryParse(stringValue(json, 'endsAt')) ??
                DateTime.tryParse(
                  '${json['endDate'] ?? json['date']}T${json['endTime']}',
                ),
            available: boolValue(json, 'available'),
          );
        })
        .where((slot) => slot.label.isNotEmpty)
        .toList();
  }

  Future<BookingInfoFormConfig> fetchBookingInfoFormConfig() async {
    final products = await _productsByType('시간제');

    return BookingInfoFormConfig(
      availableContactMethods: const [
        BookingContactMethod.call,
        BookingContactMethod.kakao,
      ],
      availableSubjects: BookingTopic.fromProduct(products.firstOrNull ?? {}),
      preQuestions: BookingPreQuestion.fromProduct(products.firstOrNull ?? {}),
      currentSituationEnabled:
          products.firstOrNull?['currentSituationEnabled'] == true,
    );
  }

  Future<Map<String, dynamic>> createReservation({
    required TimeBookingOption option,
    required BookingDateOption date,
    required BookingTimeSlot slot,
    required BookingContactMethod contactMethod,
    required BookingSubject subject,
    required String customerName,
    required String contactValue,
    required String notifyPhone,
    required String currentSituation,
    required String topicOther,
    required bool agreedTerms,
    required bool agreedPrivacy,
    List<Map<String, dynamic>> preQuestionAnswers = const [],
    String? displayDate,
    String? displayTime,
  }) async {
    final reservation = await _client.postJson(
      '/api/public/sellers/$sellerKey/reservations',
      body: {
        'productId': option.productId,
        'productOptionId': option.productOptionId,
        'customerName': customerName.trim(),
        'contactMethod': contactMethod == BookingContactMethod.call
            ? '전화'
            : '카톡',
        'contactValue': contactMethod == BookingContactMethod.call
            ? formatPhoneNumber(contactValue)
            : contactValue.trim(),
        'notifyPhone': formatPhoneNumber(notifyPhone),
        'reservedDate': _dateQuery(
          slot.startsAt ?? date.date ?? DateTime.now(),
        ),
        'reservedTime': slot.label,
        'durationMin': option.durationMinutes,
        'questionCount': null,
        'questionContents': null,
        'topicCode': subject.code,
        'topicOther': subject.isOther
            ? (topicOther.isEmpty ? subject.label : topicOther)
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
    required TimeBookingOption option,
    required BookingDateOption date,
    required BookingTimeSlot slot,
    required BookingContactMethod contactMethod,
    required String customerName,
    required String contactValue,
    required String notifyPhone,
    String? displayDate,
    String? displayTime,
  }) async {
    try {
      await _client.saveCustomerReservationPreview({
        'status': '예약확정',
        'productType': '시간제',
        'durationMin': option.durationMinutes,
        'unitPrice': option.unitPrice,
        'date': _dateQuery(date.date ?? DateTime.now()),
        'time': slot.label,
        'displayDate': displayDate,
        'displayTime': displayTime,
        'customerName': customerName.trim(),
        'contactMethod': contactMethod == BookingContactMethod.call
            ? '전화'
            : '카톡',
        'contactValue': contactMethod == BookingContactMethod.call
            ? formatPhoneNumber(contactValue)
            : contactValue.trim(),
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

  String _formatPrice(int value) {
    final source = value.toString();
    final buffer = StringBuffer();
    for (var index = 0; index < source.length; index++) {
      final remaining = source.length - index;
      buffer.write(source[index]);
      if (remaining > 1 && remaining % 3 == 1) buffer.write(',');
    }
    return '$buffer원';
  }
}
