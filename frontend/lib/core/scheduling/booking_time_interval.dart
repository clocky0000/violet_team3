/// Start-time display interval, independent of the selected consultation length.
int bookingTimeInterval(Iterable<int> durations) {
  final valid = durations.where((duration) => duration > 0).toList();
  return valid.isEmpty || valid.every((duration) => duration % 15 == 0)
      ? 15
      : 10;
}

bool validConsultationDuration(int? minutes) =>
    minutes != null && minutes >= 5 && minutes <= 1440 && minutes % 5 == 0;

int? clockMinutes(String value) {
  final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(value);
  if (match == null) return null;
  final hour = int.parse(match[1]!);
  final minute = int.parse(match[2]!);
  return (hour < 24 || (hour == 24 && minute == 0)) && minute < 60
      ? hour * 60 + minute
      : null;
}
