import '../../../core/api/api_client.dart';
import '../../../core/api/api_utils.dart';

enum SellerClosedDay {
  monday('월'),
  tuesday('화'),
  wednesday('수'),
  thursday('목'),
  friday('금'),
  saturday('토'),
  sunday('일');

  const SellerClosedDay(this.label);

  final String label;
}

class SellerClosedDaySettings {
  const SellerClosedDaySettings({
    required this.regularEnabled,
    required this.temporaryEnabled,
    required this.regularClosedDays,
    required this.temporaryClosedDates,
    this.temporaryHolidayIds = const <String, int>{},
  });

  final bool regularEnabled;
  final bool temporaryEnabled;
  final Set<SellerClosedDay> regularClosedDays;
  final List<DateTime> temporaryClosedDates;
  final Map<String, int> temporaryHolidayIds;
}

enum SellerReservationTimeField { start, end }

class SellerOpenReservationTimeDropdown {
  const SellerOpenReservationTimeDropdown({
    required this.day,
    required this.slotIndex,
    required this.field,
  });

  final SellerClosedDay day;
  final int slotIndex;
  final SellerReservationTimeField field;

  bool matches(
    SellerClosedDay day,
    int slotIndex,
    SellerReservationTimeField field,
  ) {
    return this.day == day &&
        this.slotIndex == slotIndex &&
        this.field == field;
  }
}

class SellerReservationTimeSlot {
  const SellerReservationTimeSlot({this.startMinute, this.endMinute});

  final int? startMinute;
  final int? endMinute;

  SellerReservationTimeSlot copyWith({int? startMinute, int? endMinute}) {
    return SellerReservationTimeSlot(
      startMinute: startMinute ?? this.startMinute,
      endMinute: endMinute ?? this.endMinute,
    );
  }
}

class SellerReservationTimeSettings {
  const SellerReservationTimeSettings({
    required this.sameForAllDays,
    required this.slotsByDay,
  });

  final bool sameForAllDays;
  final Map<SellerClosedDay, List<SellerReservationTimeSlot>> slotsByDay;
}

class SellerAvailableTimeSettingsApi {
  SellerAvailableTimeSettingsApi({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<SellerClosedDaySettings> fetchClosedDaySettings() async {
    final now = DateTime.now();
    final settings = await _client.getJson(
      '/api/seller/me/availability/settings',
      authenticated: true,
      query: {
        'from': _dateQuery(DateTime(now.year, now.month, 1)),
        'to': _dateQuery(DateTime(now.year, now.month + 2, 0)),
      },
    );
    final regular = settings['recurringHolidays'] as List? ?? [];
    final temporary = settings['holidays'] as List? ?? [];
    final regularDays = regular
        .whereType<Map<String, dynamic>>()
        .where((json) => boolValue(json, 'active', true))
        .map((json) => _closedDay(intValue(json, 'dayOfWeek', 1)))
        .toSet();
    final temporaryDates = temporary
        .whereType<Map<String, dynamic>>()
        .where((json) => boolValue(json, 'active', true))
        .map((json) => DateTime.tryParse(stringValue(json, 'holidayDate')))
        .whereType<DateTime>()
        .toList();
    final temporaryHolidayIds = <String, int>{};
    for (final json in temporary.whereType<Map<String, dynamic>>()) {
      final date = DateTime.tryParse(stringValue(json, 'holidayDate'));
      if (!boolValue(json, 'active', true) || date == null) {
        continue;
      }
      temporaryHolidayIds[dateKey(date)] = intValue(
        json,
        'id',
        intValue(json, 'holidayId'),
      );
    }
    return SellerClosedDaySettings(
      regularEnabled: regularDays.isNotEmpty,
      temporaryEnabled: temporaryDates.isNotEmpty,
      regularClosedDays: regularDays,
      temporaryClosedDates: temporaryDates,
      temporaryHolidayIds: temporaryHolidayIds,
    );
  }

  Future<SellerReservationTimeSettings> fetchReservationTimeSettings() async {
    final response = await _client.getList(
      '/api/seller/me/availability/weekly',
      authenticated: true,
    );
    return _reservationTimeSettings(response);
  }

  SellerReservationTimeSettings _reservationTimeSettings(
    List<dynamic> response,
  ) {
    final slotsByDay = _emptySlotsByDay();
    for (final json in response.whereType<Map<String, dynamic>>()) {
      if (!boolValue(json, 'active', true)) {
        continue;
      }
      final day = _closedDay(intValue(json, 'dayOfWeek', 1));
      slotsByDay[day] = [
        ...(slotsByDay[day] ?? const <SellerReservationTimeSlot>[]),
        SellerReservationTimeSlot(
          startMinute: _minuteOfDay(stringValue(json, 'startTime')),
          endMinute:
              (_minuteOfDay(stringValue(json, 'endTime')) ?? 0) +
              (boolValue(json, 'endNextDay') ? 1440 : 0),
        ),
      ];
    }
    return SellerReservationTimeSettings(
      sameForAllDays: false,
      slotsByDay: slotsByDay.map((day, slots) {
        return MapEntry(
          day,
          slots.isEmpty ? const [SellerReservationTimeSlot()] : slots,
        );
      }),
    );
  }

  Future<void> saveRegularClosedDays(Set<SellerClosedDay> selectedDays) async {
    await _client.putList(
      '/api/seller/me/availability/regular-holidays/bulk',
      authenticated: true,
      body: {'daysOfWeek': selectedDays.map((day) => day.index + 1).toList()},
    );
  }

  Future<int?> addTemporaryClosedDate(DateTime date) async {
    final response = await _client.postJson(
      '/api/seller/me/availability/holidays',
      authenticated: true,
      body: {
        'holidayDate': dateKey(date),
        'reason': '임시 휴무',
        'recurring': false,
        'active': true,
      },
    );
    final id = intValue(response, 'id', intValue(response, 'holidayId'));
    return id == 0 ? null : id;
  }

  Future<void> deleteTemporaryClosedDate(int? holidayId) async {
    if (holidayId == null || holidayId == 0) {
      return;
    }
    await _client.deleteJson(
      '/api/seller/me/availability/holidays/$holidayId',
      authenticated: true,
    );
  }

  Future<void> setTemporaryClosedDateActive({
    required int holidayId,
    required bool active,
  }) async {
    await _client.patchJson(
      '/api/seller/me/availability/holidays/$holidayId/activation',
      authenticated: true,
      body: {'active': active},
    );
  }

  Future<SellerReservationTimeSettings> saveReservationTimeSettings({
    required Map<SellerClosedDay, List<SellerReservationTimeSlot>> slotsByDay,
    required Set<SellerClosedDay> closedDays,
  }) async {
    final schedules = <Map<String, dynamic>>[];
    for (final day in SellerClosedDay.values) {
      if (closedDays.contains(day)) {
        continue;
      }
      for (final slot
          in slotsByDay[day] ?? const <SellerReservationTimeSlot>[]) {
        final start = slot.startMinute;
        final end = slot.endMinute;
        if (start == null || end == null || start >= end) {
          continue;
        }
        schedules.add({
          'dayOfWeek': day.index + 1,
          'startTime': _timeValue(start),
          'endTime': _timeValue(end % 1440),
          'endNextDay': end >= 1440,
        });
      }
    }
    final response = await _client.putList(
      '/api/seller/me/availability/weekly',
      authenticated: true,
      body: schedules,
    );
    return _reservationTimeSettings(response);
  }

  Map<SellerClosedDay, List<SellerReservationTimeSlot>> _emptySlotsByDay() {
    return {
      for (final day in SellerClosedDay.values)
        day: <SellerReservationTimeSlot>[],
    };
  }

  SellerClosedDay _closedDay(int dayOfWeek) {
    return SellerClosedDay.values[(dayOfWeek - 1).clamp(0, 6)];
  }

  int? _minuteOfDay(String time) {
    final parts = time.split(':');
    if (parts.length < 2) {
      return null;
    }
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      return null;
    }
    return hour * 60 + minute;
  }

  String _dateQuery(DateTime date) {
    return dateKey(date);
  }

  String dateKey(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String _timeValue(int minute) {
    final hour = minute ~/ 60;
    final min = minute % 60;
    return '${hour.toString().padLeft(2, '0')}:'
        '${min.toString().padLeft(2, '0')}';
  }
}
