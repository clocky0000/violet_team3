String stringValue(
  Map<String, dynamic> json,
  String key, [
  String fallback = '',
]) {
  final value = json[key];
  return value == null ? fallback : value.toString();
}

int intValue(Map<String, dynamic> json, String key, [int fallback = 0]) {
  final value = json[key];
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

bool boolValue(Map<String, dynamic> json, String key, [bool fallback = false]) {
  final value = json[key];
  if (value is bool) {
    return value;
  }
  return fallback;
}

String formatKoreanDate(String? isoDate) {
  final date = DateTime.tryParse(isoDate ?? '');
  if (date == null) {
    return isoDate ?? '';
  }
  return '${date.month}월 ${date.day}일';
}

String formatKoreanDateTime(String? isoDateTime) {
  final dateTime = DateTime.tryParse(isoDateTime ?? '');
  if (dateTime == null) {
    return isoDateTime ?? '';
  }
  return '${dateTime.month}월 ${dateTime.day}일 '
      '${dateTime.hour.toString().padLeft(2, '0')}:'
      '${dateTime.minute.toString().padLeft(2, '0')} 접수';
}

String weekdayLabel(DateTime date) {
  const labels = ['월', '화', '수', '목', '금', '토', '일'];
  return labels[date.weekday - 1];
}

int startSlotFromTime(String? time) {
  final parts = (time ?? '').split(':');
  if (parts.length < 2) {
    return 0;
  }
  final hour = int.tryParse(parts[0]) ?? 9;
  final minute = int.tryParse(parts[1]) ?? 0;
  final minutes = hour * 60 + minute;
  if (minutes <= 60) {
    return minutes ~/ 15;
  }
  if (minutes < 20 * 60) {
    return 4;
  }
  return 5 + (minutes - 20 * 60) ~/ 15;
}

String normalizeSellerStatus(String status) {
  return switch (status) {
    '승인대기' => 'waiting',
    '예약확정' => 'confirmed',
    '진행완료' => 'complete',
    '고객취소' => 'cancelRequested',
    _ => status,
  };
}

/// Display a server local time without seconds; do not convert time zones.
String formatHourMinute(String? time) {
  final value = time?.trim() ?? '';
  final match = RegExp(
    r'^(\d{1,2}):(\d{2})(?::\d{2}(?:\.\d+)?)?$',
  ).firstMatch(value);
  if (match == null) return value;
  return '${match[1]!.padLeft(2, '0')}:${match[2]}';
}
