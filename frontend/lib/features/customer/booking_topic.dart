/// A selectable topic as supplied by the public product API.
class BookingTopic {
  const BookingTopic(this.code, this.label);
  final String code;
  final String label;
  bool get isOther => code == 'ETC' || code == '기타' || label == '기타';

  static const love = BookingTopic('LOVE', '연애운');
  static const reunion = BookingTopic('REUNION', '재회운');
  static const pass = BookingTopic('PASS', '합격운');
  static const etc = BookingTopic('ETC', '기타');
  static const values = [love, reunion, pass, etc];

  static List<BookingTopic> fromProduct(Map<String, dynamic> product) {
    final topics = product['topics'];
    if (topics is! List || product['subjectEnabled'] == false) return [];
    return topics
        .whereType<Map<String, dynamic>>()
        .map(
          (topic) => BookingTopic(
            topic['code']?.toString() ?? '',
            topic['label']?.toString() ?? '',
          ),
        )
        .where((topic) => topic.code.isNotEmpty && topic.label.isNotEmpty)
        .toList();
  }

  @override
  bool operator ==(Object other) => other is BookingTopic && other.code == code;
  @override
  int get hashCode => code.hashCode;
}
