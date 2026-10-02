import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'seller_available_time_settings_api.dart';
import 'seller_available_time_settings_components.dart';

enum _SellerAvailableTimeStep { home, reservationTime }

class _SellerAvailableTimeInitialSettings {
  const _SellerAvailableTimeInitialSettings({
    required this.closedDaySettings,
    required this.reservationTimeSettings,
  });

  final SellerClosedDaySettings closedDaySettings;
  final SellerReservationTimeSettings reservationTimeSettings;
}

class SellerAvailableTimeSettingsScreen extends StatefulWidget {
  const SellerAvailableTimeSettingsScreen({super.key});

  @override
  State<SellerAvailableTimeSettingsScreen> createState() =>
      _SellerAvailableTimeSettingsScreenState();
}

class _SellerAvailableTimeSettingsScreenState
    extends State<SellerAvailableTimeSettingsScreen> {
  final SellerAvailableTimeSettingsApi _api = SellerAvailableTimeSettingsApi();

  late final Future<_SellerAvailableTimeInitialSettings> _initialSettings =
      _loadInitialSettings();

  _SellerAvailableTimeStep _step = _SellerAvailableTimeStep.home;
  bool _loaded = false;
  bool _savingReservationTimes = false;
  _SellerAvailableTimeInitialSettings? _lastSettings;
  bool _sameForAllReservationDays = false;
  bool _daySheetOpen = false;
  bool _dateSheetOpen = false;
  Set<SellerClosedDay> _selectedDays = const <SellerClosedDay>{};
  Set<SellerClosedDay> _draftSelectedDays = const <SellerClosedDay>{};
  List<DateTime> _temporaryDates = const <DateTime>[];
  Map<String, int> _temporaryHolidayIds = const <String, int>{};
  Map<SellerClosedDay, List<SellerReservationTimeSlot>> _reservationSlots =
      _emptyReservationSlots();
  SellerOpenReservationTimeDropdown? _openReservationDropdown;
  DateTime? _draftTemporaryDate;

  Future<_SellerAvailableTimeInitialSettings> _loadInitialSettings() async {
    final closedDaySettings = await _api.fetchClosedDaySettings();
    final reservationTimeSettings = await _api.fetchReservationTimeSettings();

    return _SellerAvailableTimeInitialSettings(
      closedDaySettings: closedDaySettings,
      reservationTimeSettings: reservationTimeSettings,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _hasModalOverlay
          ? AppColors.black.withValues(alpha: 0.5)
          : AppColors.baseWhite,
      body: FutureBuilder<_SellerAvailableTimeInitialSettings>(
        future: _initialSettings,
        builder: (context, snapshot) {
          if (snapshot.hasData && !_loaded) {
            final settings = snapshot.data!;
            _lastSettings = settings;
            final closedDaySettings = settings.closedDaySettings;
            final reservationTimeSettings = settings.reservationTimeSettings;
            _selectedDays = closedDaySettings.regularClosedDays;
            _temporaryDates = closedDaySettings.temporaryClosedDates;
            _temporaryHolidayIds = closedDaySettings.temporaryHolidayIds;
            _sameForAllReservationDays = reservationTimeSettings.sameForAllDays;
            _reservationSlots = _normalizedReservationSlots(
              reservationTimeSettings.slotsByDay,
            );
            _loaded = true;
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: double.infinity),
              child: SizedBox.expand(
                child: AbsorbPointer(
                  absorbing: _savingReservationTimes,
                  child: ColoredBox(
                    color: AppColors.baseWhite,
                    child: _content,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget get _content {
    return switch (_step) {
      _SellerAvailableTimeStep.home => SellerClosedDaysScreenContent(
        reservationSlots: _reservationSlots,
        onReservationTimeTap: () =>
            setState(() => _step = _SellerAvailableTimeStep.reservationTime),
        selectedDays: _selectedDays,
        temporaryDates: _temporaryDates,
        daySheetOpen: _daySheetOpen,
        draftSelectedDays: _draftSelectedDays,
        dateSheetOpen: _dateSheetOpen,
        draftTemporaryDate: _draftTemporaryDate,
        onBack: () => Navigator.of(context).pop(),
        onOpenDaySheet: _openDaySheet,
        onCloseDaySheet: () => setState(() => _daySheetOpen = false),
        onDraftDayToggle: _toggleDraftDay,
        onConfirmDaySheet: _confirmDaySheet,
        onTemporaryAddTap: _openDateSheet,
        onCloseDateSheet: () => setState(() => _dateSheetOpen = false),
        onDraftDateChanged: (date) =>
            setState(() => _draftTemporaryDate = date),
        onConfirmDateSheet: _confirmDateSheet,
        onDeleteTemporaryDate: _deleteTemporaryDate,
      ),
      _SellerAvailableTimeStep.reservationTime =>
        SellerReservationTimeScreenContent(
          sameForAllDays: _sameForAllReservationDays,
          closedDays: _selectedDays,
          slotsByDay: _reservationSlots,
          openDropdown: _openReservationDropdown,
          onBack: () => setState(() {
            _openReservationDropdown = null;
            _step = _SellerAvailableTimeStep.home;
          }),
          onSameForAllChanged: _setSameForAllReservationDays,
          onDropdownTap: _toggleReservationDropdown,
          onTimeSelected: _selectReservationTime,
          onSave: _saveReservationTimeSettings,
        ),
    };
  }

  void _openDaySheet() {
    setState(() {
      _draftSelectedDays = {..._selectedDays};
      _daySheetOpen = true;
    });
  }

  void _toggleDraftDay(SellerClosedDay day) {
    setState(() {
      if (_draftSelectedDays.contains(day)) {
        _draftSelectedDays = {
          for (final selectedDay in _draftSelectedDays)
            if (selectedDay != day) selectedDay,
        };
      } else {
        _draftSelectedDays = {..._draftSelectedDays, day};
      }
    });
  }

  void _confirmDaySheet() {
    final nextDays = {..._draftSelectedDays};
    setState(() {
      _selectedDays = nextDays;
      _daySheetOpen = false;
    });
    _saveRegularClosedDaysForPreview(nextDays);
  }

  void _openDateSheet() {
    setState(() {
      _draftTemporaryDate = null;
      _dateSheetOpen = true;
    });
  }

  void _confirmDateSheet() {
    final date = _draftTemporaryDate;
    if (date == null) {
      return;
    }
    final exists = _temporaryDates.any(
      (existing) =>
          existing.year == date.year &&
          existing.month == date.month &&
          existing.day == date.day,
    );

    setState(() {
      if (!exists) {
        _temporaryDates = [..._temporaryDates, date];
      }
      _dateSheetOpen = false;
    });
    if (!exists) {
      _addTemporaryDateForPreview(date);
    }
  }

  void _deleteTemporaryDate(int index) {
    final date = _temporaryDates[index];
    final key = _dateKey(date);
    final holidayId = _temporaryHolidayIds[key];
    setState(() {
      _temporaryDates = [
        for (var i = 0; i < _temporaryDates.length; i++)
          if (i != index) _temporaryDates[i],
      ];
      _temporaryHolidayIds = {
        for (final entry in _temporaryHolidayIds.entries)
          if (entry.key != key) entry.key: entry.value,
      };
    });
    _deleteTemporaryDateForPreview(holidayId);
  }

  void _setSameForAllReservationDays(bool value) {
    setState(() {
      _sameForAllReservationDays = value;
      _openReservationDropdown = null;
      if (!value) {
        return;
      }

      final template = _firstConfiguredReservationSlot();
      _reservationSlots = {
        for (final day in SellerClosedDay.values)
          day: _selectedDays.contains(day)
              ? _reservationSlots[day] ?? const [SellerReservationTimeSlot()]
              : [template],
      };
    });
  }

  void _toggleReservationDropdown(
    SellerClosedDay day,
    int slotIndex,
    SellerReservationTimeField field,
  ) {
    if (_selectedDays.contains(day)) {
      return;
    }

    setState(() {
      final openDropdown = _openReservationDropdown;
      if (openDropdown != null && openDropdown.matches(day, slotIndex, field)) {
        _openReservationDropdown = null;
      } else {
        _openReservationDropdown = SellerOpenReservationTimeDropdown(
          day: day,
          slotIndex: slotIndex,
          field: field,
        );
      }
    });
  }

  void _selectReservationTime(int minute) {
    final dropdown = _openReservationDropdown;
    if (dropdown == null) {
      return;
    }

    setState(() {
      _reservationSlots = _updatedReservationSlots(
        _reservationSlots,
        dropdown.day,
        dropdown.slotIndex,
        dropdown.field,
        minute,
      );

      if (_sameForAllReservationDays) {
        final selectedSlot =
            _reservationSlots[dropdown.day]![dropdown.slotIndex];
        _reservationSlots = {
          for (final day in SellerClosedDay.values)
            day: _selectedDays.contains(day)
                ? _reservationSlots[day] ?? const [SellerReservationTimeSlot()]
                : [selectedSlot],
        };
      }

      _openReservationDropdown = null;
    });
  }

  SellerReservationTimeSlot _firstConfiguredReservationSlot() {
    for (final day in SellerClosedDay.values) {
      if (_selectedDays.contains(day)) {
        continue;
      }
      final slots = _reservationSlots[day] ?? const [];
      for (final slot in slots) {
        if (slot.startMinute != null || slot.endMinute != null) {
          return slot;
        }
      }
    }

    return const SellerReservationTimeSlot(
      startMinute: 20 * 60,
      endMinute: 25 * 60,
    );
  }

  Future<void> _saveReservationTimeSettings() async {
    if (_savingReservationTimes) return;
    setState(() {
      _savingReservationTimes = true;
      _openReservationDropdown = null;
    });
    try {
      final saved = await _api.saveReservationTimeSettings(
        slotsByDay: _reservationSlots,
        closedDays: _selectedDays,
      );
      if (!mounted) return;
      setState(() {
        _reservationSlots = _normalizedReservationSlots(saved.slotsByDay);
        final last = _lastSettings;
        if (last != null) {
          _lastSettings = _SellerAvailableTimeInitialSettings(
            closedDaySettings: last.closedDaySettings,
            reservationTimeSettings: saved,
          );
        }
        _step = _SellerAvailableTimeStep.home;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _savingReservationTimes = false);
    }
  }

  Future<void> _saveRegularClosedDaysForPreview(
    Set<SellerClosedDay> selectedDays,
  ) async {
    try {
      await _api.saveRegularClosedDays(selectedDays);
    } catch (error) {
      _restoreSettings(error);
    }
  }

  Future<void> _addTemporaryDateForPreview(DateTime date) async {
    try {
      final id = await _api.addTemporaryClosedDate(date);
      if (!mounted || id == null) {
        return;
      }
      setState(() {
        _temporaryHolidayIds = {..._temporaryHolidayIds, _dateKey(date): id};
      });
    } catch (error) {
      _restoreSettings(error);
    }
  }

  Future<void> _deleteTemporaryDateForPreview(int? holidayId) async {
    try {
      await _api.deleteTemporaryClosedDate(holidayId);
    } catch (error) {
      _restoreSettings(error);
    }
  }

  void _restoreSettings(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error.toString())));
    setState(() {
      final last = _lastSettings;
      _selectedDays = last?.closedDaySettings.regularClosedDays ?? {};
      _temporaryDates = last?.closedDaySettings.temporaryClosedDates ?? [];
      _temporaryHolidayIds = last?.closedDaySettings.temporaryHolidayIds ?? {};
      _reservationSlots =
          last?.reservationTimeSettings.slotsByDay ?? _emptyReservationSlots();
      _loaded = true;
    });
  }

  String _dateKey(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  bool get _hasModalOverlay {
    return _daySheetOpen || _dateSheetOpen;
  }
}

Map<SellerClosedDay, List<SellerReservationTimeSlot>> _emptyReservationSlots() {
  return {
    for (final day in SellerClosedDay.values)
      day: const [SellerReservationTimeSlot()],
  };
}

Map<SellerClosedDay, List<SellerReservationTimeSlot>>
_normalizedReservationSlots(
  Map<SellerClosedDay, List<SellerReservationTimeSlot>> slotsByDay,
) {
  return {
    for (final day in SellerClosedDay.values)
      day: (slotsByDay[day] == null || slotsByDay[day]!.isEmpty)
          ? const [SellerReservationTimeSlot()]
          : [...slotsByDay[day]!],
  };
}

Map<SellerClosedDay, List<SellerReservationTimeSlot>> _updatedReservationSlots(
  Map<SellerClosedDay, List<SellerReservationTimeSlot>> slotsByDay,
  SellerClosedDay day,
  int slotIndex,
  SellerReservationTimeField field,
  int minute,
) {
  final slots = [
    ...(slotsByDay[day] ?? const [SellerReservationTimeSlot()]),
  ];
  while (slots.length <= slotIndex) {
    slots.add(const SellerReservationTimeSlot());
  }

  final currentSlot = slots[slotIndex];
  final normalizedMinute =
      field == SellerReservationTimeField.end &&
          currentSlot.startMinute != null &&
          minute <= currentSlot.startMinute!
      ? minute + 24 * 60
      : minute;

  slots[slotIndex] = switch (field) {
    SellerReservationTimeField.start => currentSlot.copyWith(
      startMinute: normalizedMinute,
    ),
    SellerReservationTimeField.end => currentSlot.copyWith(
      endMinute: normalizedMinute,
    ),
  };

  return {...slotsByDay, day: slots};
}
