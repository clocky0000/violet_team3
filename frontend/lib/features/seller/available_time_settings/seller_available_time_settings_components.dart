import '../../../core/widgets/toggle_button.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/add_question_button.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/dropdown_time_select.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/time_select_list.dart';
import '../seller_components.dart';
import 'seller_available_time_settings_api.dart';

class SellerClosedDaysScreenContent extends StatelessWidget {
  const SellerClosedDaysScreenContent({
    super.key,
    required this.selectedDays,
    required this.temporaryDates,
    required this.daySheetOpen,
    required this.draftSelectedDays,
    required this.dateSheetOpen,
    required this.draftTemporaryDate,
    required this.onBack,
    required this.onOpenDaySheet,
    required this.onCloseDaySheet,
    required this.onDraftDayToggle,
    required this.onConfirmDaySheet,
    required this.onTemporaryAddTap,
    required this.onCloseDateSheet,
    required this.onDraftDateChanged,
    required this.onConfirmDateSheet,
    required this.onDeleteTemporaryDate,
    required this.onReservationTimeTap,
    this.reservationSlots = const {},
  });

  final Set<SellerClosedDay> selectedDays;
  final List<DateTime> temporaryDates;
  final bool daySheetOpen;
  final Set<SellerClosedDay> draftSelectedDays;
  final bool dateSheetOpen;
  final DateTime? draftTemporaryDate;
  final VoidCallback onBack;
  final VoidCallback onOpenDaySheet;
  final VoidCallback onCloseDaySheet;
  final ValueChanged<SellerClosedDay> onDraftDayToggle;
  final VoidCallback onConfirmDaySheet;
  final VoidCallback onTemporaryAddTap;
  final VoidCallback onCloseDateSheet;
  final ValueChanged<DateTime> onDraftDateChanged;
  final VoidCallback onConfirmDateSheet;
  final ValueChanged<int> onDeleteTemporaryDate;
  final VoidCallback onReservationTimeTap;
  final Map<SellerClosedDay, List<SellerReservationTimeSlot>> reservationSlots;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 80),
          child: Column(
            children: [
              const SellerMockStatusBar(),
              NavBarTop(title: '예약 가능 시간 설정', onBack: onBack),
              const SizedBox(height: 28),
              const _SettingsSectionHeading(
                title: '휴무일',
                description: '예약을 받지 않을 날짜를 설정해요.',
              ),
              const SizedBox(height: 24),
              SellerClosedDaySection(
                title: '정기 휴무일',
                description: '매주 반복해서 쉬는 요일을 선택해주세요.',
                child: Column(
                  children: [
                    if (selectedDays.isNotEmpty) ...[
                      SellerRegularClosedDaySummary(selectedDays: selectedDays),
                      const SizedBox(height: 8),
                    ],
                    SellerPlainActionButton(
                      label: '요일 선택',
                      onTap: onOpenDaySheet,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SellerClosedDaySection(
                title: '임시 휴무일',
                description: '특정 날짜에만 예약을 받지 않을 수 있어요.',
                child: Column(
                  children: [
                    for (
                      var index = 0;
                      index < temporaryDates.length;
                      index++
                    ) ...[
                      SellerTemporaryClosedDateCard(
                        date: temporaryDates[index],
                        onDeleteTap: () => onDeleteTemporaryDate(index),
                      ),
                      const SizedBox(height: 8),
                    ],
                    AddQuestionButton(
                      width: double.infinity,
                      label: '추가하기',
                      onTap: onTemporaryAddTap,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const _Division(),
              const SizedBox(height: 28),
              const _SettingsSectionHeading(
                title: '예약 시간',
                description: '예약 가능한 요일의 상담 시간을 설정해요.',
              ),
              const SizedBox(height: 20),
              SellerReservationTimeSummary(
                closedDays: selectedDays,
                slotsByDay: reservationSlots,
              ),
              SellerPlainActionButton(
                label: '시간 선택',
                onTap: onReservationTimeTap,
              ),
            ],
          ),
        ),
        if (daySheetOpen)
          SellerRegularClosedDaySheet(
            selectedDays: draftSelectedDays,
            onToggleDay: onDraftDayToggle,
            onCancel: onCloseDaySheet,
            onConfirm: onConfirmDaySheet,
          ),
        if (dateSheetOpen)
          SellerTemporaryClosedDateSheet(
            closedDays: selectedDays,
            existingDates: temporaryDates,
            selectedDate: draftTemporaryDate,
            onDateChanged: onDraftDateChanged,
            onCancel: onCloseDateSheet,
            onConfirm: onConfirmDateSheet,
          ),
      ],
    );
  }
}

class SellerReservationTimeScreenContent extends StatelessWidget {
  const SellerReservationTimeScreenContent({
    super.key,
    required this.sameForAllDays,
    required this.closedDays,
    required this.slotsByDay,
    required this.openDropdown,
    required this.onBack,
    required this.onSameForAllChanged,
    required this.onDropdownTap,
    required this.onTimeSelected,
    required this.onSave,
  });

  final bool sameForAllDays;
  final Set<SellerClosedDay> closedDays;
  final Map<SellerClosedDay, List<SellerReservationTimeSlot>> slotsByDay;
  final SellerOpenReservationTimeDropdown? openDropdown;
  final VoidCallback onBack;
  final ValueChanged<bool> onSameForAllChanged;
  final void Function(
    SellerClosedDay day,
    int slotIndex,
    SellerReservationTimeField field,
  )
  onDropdownTap;
  final ValueChanged<int> onTimeSelected;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final visibleDropdown = openDropdown;
    final dropdownLink = LayerLink();

    return Column(
      children: [
        const SellerMockStatusBar(),
        NavBarTop(title: '예약 시간', onBack: onBack),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: visibleDropdown == null ? 20 : 265,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    const SizedBox(height: 28),
                    SizedBox(
                      width: MediaQuery.sizeOf(context).width - 40,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '휴무일 제외 모든 요일 동일하게 설정',
                              style: AppTextStyles.title14SemiBold.copyWith(
                                color: AppColors.gray900,
                              ),
                            ),
                          ),
                          ToggleButton(
                            value: sameForAllDays,
                            onChanged: onSameForAllChanged,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    const _Division(),
                    const SizedBox(height: 28),
                    Column(
                      children: [
                        for (final day in SellerClosedDay.values) ...[
                          SellerReservationDayTimeSection(
                            day: day,
                            closed: closedDays.contains(day),
                            slots:
                                slotsByDay[day] ??
                                const [SellerReservationTimeSlot()],
                            openDropdown: openDropdown,
                            dropdownLink: dropdownLink,
                            onDropdownTap: onDropdownTap,
                          ),
                          if (day != SellerClosedDay.values.last)
                            const SizedBox(height: 20),
                        ],
                      ],
                    ),
                    const SizedBox(height: 44),
                    AppButton(
                      width: MediaQuery.sizeOf(context).width - 40,
                      label: '저장',
                      onPressed: onSave,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
                if (visibleDropdown != null)
                  Positioned(
                    left: 0,
                    top: 0,
                    child: CompositedTransformFollower(
                      link: dropdownLink,
                      targetAnchor: Alignment.bottomLeft,
                      offset: const Offset(0, 4),
                      showWhenUnlinked: false,
                      child: TimeSelectList(
                        width: (MediaQuery.sizeOf(context).width - 48) / 2,
                        times: _timesFor(visibleDropdown.field),
                        selectedIndex: _selectedTimeIndex(
                          visibleDropdown,
                          slotsByDay,
                        ),
                        onChanged: (selectedIndex) {
                          final values = _minutesFor(visibleDropdown.field);
                          onTimeSelected(values[selectedIndex]);
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SellerReservationDayTimeSection extends StatelessWidget {
  const SellerReservationDayTimeSection({
    super.key,
    required this.day,
    required this.closed,
    required this.slots,
    required this.openDropdown,
    this.dropdownLink,
    required this.onDropdownTap,
  });

  final SellerClosedDay day;
  final bool closed;
  final List<SellerReservationTimeSlot> slots;
  final SellerOpenReservationTimeDropdown? openDropdown;
  final LayerLink? dropdownLink;
  final void Function(
    SellerClosedDay day,
    int slotIndex,
    SellerReservationTimeField field,
  )
  onDropdownTap;

  @override
  Widget build(BuildContext context) {
    final safeSlots = slots.isEmpty
        ? const [SellerReservationTimeSlot()]
        : slots;

    return SizedBox(
      width: MediaQuery.sizeOf(context).width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    day.label,
                    style: AppTextStyles.title16SemiBold.copyWith(
                      color: AppColors.black,
                    ),
                  ),
                ),
                if (closed)
                  Text(
                    '휴무일',
                    style: AppTextStyles.body12Medium.copyWith(
                      color: AppColors.red500,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          for (var index = 0; index < safeSlots.length; index++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _SellerReservationTimeRow(
                day: day,
                slotIndex: index,
                slot: safeSlots[index],
                closed: closed,
                openDropdown: openDropdown,
                dropdownLink: dropdownLink,
                onDropdownTap: onDropdownTap,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SellerReservationTimeRow extends StatelessWidget {
  const _SellerReservationTimeRow({
    required this.day,
    required this.slotIndex,
    required this.slot,
    required this.closed,
    required this.openDropdown,
    this.dropdownLink,
    required this.onDropdownTap,
  });

  final SellerClosedDay day;
  final int slotIndex;
  final SellerReservationTimeSlot slot;
  final bool closed;
  final SellerOpenReservationTimeDropdown? openDropdown;
  final LayerLink? dropdownLink;
  final void Function(
    SellerClosedDay day,
    int slotIndex,
    SellerReservationTimeField field,
  )
  onDropdownTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        DropdownTimeSelect(
          layerLink:
              (openDropdown?.matches(
                    day,
                    slotIndex,
                    SellerReservationTimeField.start,
                  ) ??
                  false)
              ? dropdownLink
              : null,
          label: closed
              ? '휴무'
              : _timeLabel(
                  slot.startMinute,
                  placeholder: '시작 시간',
                  nextDay: false,
                ),
          width: (MediaQuery.sizeOf(context).width - 48) / 2,
          state: _dropdownState(SellerReservationTimeField.start),
          onTap: closed
              ? null
              : () => onDropdownTap(
                  day,
                  slotIndex,
                  SellerReservationTimeField.start,
                ),
        ),
        const SizedBox(width: 8),
        DropdownTimeSelect(
          layerLink:
              (openDropdown?.matches(
                    day,
                    slotIndex,
                    SellerReservationTimeField.end,
                  ) ??
                  false)
              ? dropdownLink
              : null,
          label: closed
              ? '휴무'
              : _timeLabel(
                  slot.endMinute,
                  placeholder: '종료 시간',
                  nextDay: (slot.endMinute ?? 0) >= 24 * 60,
                ),
          width: (MediaQuery.sizeOf(context).width - 48) / 2,
          state: _dropdownState(SellerReservationTimeField.end),
          onTap: closed
              ? null
              : () => onDropdownTap(
                  day,
                  slotIndex,
                  SellerReservationTimeField.end,
                ),
        ),
      ],
    );
  }

  DropdownTimeSelectState _dropdownState(SellerReservationTimeField field) {
    if (closed) {
      return DropdownTimeSelectState.disabled;
    }

    final selectedMinute = switch (field) {
      SellerReservationTimeField.start => slot.startMinute,
      SellerReservationTimeField.end => slot.endMinute,
    };
    if (openDropdown?.matches(day, slotIndex, field) ?? false) {
      return DropdownTimeSelectState.focus;
    }

    return selectedMinute == null
        ? DropdownTimeSelectState.empty
        : DropdownTimeSelectState.selected;
  }
}

int _selectedTimeIndex(
  SellerOpenReservationTimeDropdown openDropdown,
  Map<SellerClosedDay, List<SellerReservationTimeSlot>> slotsByDay,
) {
  final slots =
      slotsByDay[openDropdown.day] ?? const [SellerReservationTimeSlot()];
  final slot = openDropdown.slotIndex < slots.length
      ? slots[openDropdown.slotIndex]
      : const SellerReservationTimeSlot();
  final minute = switch (openDropdown.field) {
    SellerReservationTimeField.start => slot.startMinute,
    SellerReservationTimeField.end =>
      slot.endMinute == null ? null : slot.endMinute! % (24 * 60),
  };
  final values = _minutesFor(openDropdown.field);
  final index = minute == null ? 0 : values.indexOf(minute);

  return index < 0 ? 0 : index;
}

class SellerClosedDaySection extends StatelessWidget {
  const SellerClosedDaySection({
    super.key,
    required this.title,
    required this.description,
    this.child,
  });

  final String title;
  final String description;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width - 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.title16SemiBold.copyWith(
                    color: AppColors.gray800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: AppTextStyles.body12Regular.copyWith(
              color: AppColors.gray500,
            ),
          ),
          if (child != null) ...[const SizedBox(height: 10), child!],
        ],
      ),
    );
  }
}

class SellerPlainActionButton extends StatelessWidget {
  const SellerPlainActionButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: MediaQuery.sizeOf(context).width - 40,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.coolGray200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: AppTextStyles.body12Medium.copyWith(color: AppColors.gray600),
        ),
      ),
    );
  }
}

class SellerRegularClosedDaySummary extends StatelessWidget {
  const SellerRegularClosedDaySummary({super.key, required this.selectedDays});

  final Set<SellerClosedDay> selectedDays;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width - 40,
      height: 43,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        border: Border.all(color: AppColors.coolGray200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Text(
            '매주',
            style: AppTextStyles.body12Medium.copyWith(
              color: AppColors.gray700,
            ),
          ),
          const Spacer(),
          Text(
            _dayLabels(selectedDays),
            style: AppTextStyles.body12SemiBold.copyWith(
              color: AppColors.primary500,
            ),
          ),
        ],
      ),
    );
  }
}

class SellerTemporaryClosedDateCard extends StatelessWidget {
  const SellerTemporaryClosedDateCard({
    super.key,
    required this.date,
    required this.onDeleteTap,
  });

  final DateTime date;
  final VoidCallback onDeleteTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.sizeOf(context).width - 40,
      height: 43,
      padding: const EdgeInsets.only(left: 16, right: 8),
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        border: Border.all(color: AppColors.coolGray200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Text(
            _temporaryDateLabel(date),
            style: AppTextStyles.body12Medium.copyWith(
              color: AppColors.gray700,
            ),
          ),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDeleteTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.gray200,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '삭제',
                style: AppTextStyles.body12Medium.copyWith(
                  color: AppColors.gray600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SellerRegularClosedDaySheet extends StatelessWidget {
  const SellerRegularClosedDaySheet({
    super.key,
    required this.selectedDays,
    required this.onToggleDay,
    required this.onCancel,
    required this.onConfirm,
  });

  final Set<SellerClosedDay> selectedDays;
  final ValueChanged<SellerClosedDay> onToggleDay;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onCancel,
            child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            width: MediaQuery.sizeOf(context).width,
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '정기 휴무일 선택',
                  style: AppTextStyles.title16SemiBold.copyWith(
                    color: AppColors.gray800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '매주 반복해서 쉬는 요일을 선택해주세요. (복수 선택 가능)',
                  style: AppTextStyles.body12Regular.copyWith(
                    color: AppColors.gray700,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    for (final day in SellerClosedDay.values) ...[
                      Expanded(
                        child: TimeButton(
                          label: day.label,
                          selected: selectedDays.contains(day),
                          onTap: () => onToggleDay(day),
                        ),
                      ),
                      if (day != SellerClosedDay.values.last)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 40),
                Row(
                  children: [
                    AppButton(
                      width: (MediaQuery.sizeOf(context).width - 48) / 2,
                      label: '취소',
                      type: AppButtonType.neutral,
                      size: AppButtonSize.small,
                      onPressed: onCancel,
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      width: (MediaQuery.sizeOf(context).width - 48) / 2,
                      label: '완료',
                      size: AppButtonSize.small,
                      onPressed: onConfirm,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class TimeButton extends StatelessWidget {
  const TimeButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary900 : AppColors.coolGray200,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: AppTextStyles.title14Medium.copyWith(
            color: selected ? AppColors.baseWhite : AppColors.gray600,
          ),
        ),
      ),
    );
  }
}

class SellerTemporaryClosedDateSheet extends StatefulWidget {
  const SellerTemporaryClosedDateSheet({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
    required this.onCancel,
    required this.onConfirm,
    this.closedDays = const {},
    this.existingDates = const [],
  });

  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateChanged;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  final Set<SellerClosedDay> closedDays;
  final List<DateTime> existingDates;
  @override
  State<SellerTemporaryClosedDateSheet> createState() =>
      _SellerTemporaryClosedDateSheetState();
}

class _SellerTemporaryClosedDateSheetState
    extends State<SellerTemporaryClosedDateSheet> {
  late DateTime _month = DateTime(
    (widget.selectedDate ?? DateTime.now()).year,
    (widget.selectedDate ?? DateTime.now()).month,
  );
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: widget.onCancel,
            child: ColoredBox(color: AppColors.black.withValues(alpha: 0.5)),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            width: MediaQuery.sizeOf(context).width,
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${_month.year}년 ${_month.month}월',
                      style: AppTextStyles.title18SemiBold.copyWith(
                        color: AppColors.gray900,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: '이전 달',
                      onPressed: () => setState(
                        () => _month = DateTime(_month.year, _month.month - 1),
                      ),
                      icon: const RotatedBox(
                        quarterTurns: 2,
                        child: AppIcon(
                          name: AppIconName.chevronForward,
                          size: 16,
                          color: AppColors.gray500,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: '다음 달',
                      onPressed: () => setState(
                        () => _month = DateTime(_month.year, _month.month + 1),
                      ),
                      icon: const AppIcon(
                        name: AppIconName.chevronForward,
                        size: 16,
                        color: AppColors.gray500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const _CalendarWeekHeader(),
                const SizedBox(height: 8),
                _CalendarGrid(
                  month: _month,
                  closedDays: widget.closedDays,
                  existingDates: widget.existingDates,
                  selectedDate: widget.selectedDate,
                  onDateChanged: widget.onDateChanged,
                ),
                const SizedBox(height: 40),
                Row(
                  children: [
                    AppButton(
                      width: (MediaQuery.sizeOf(context).width - 48) / 2,
                      label: '취소',
                      type: AppButtonType.neutral,
                      size: AppButtonSize.small,
                      onPressed: widget.onCancel,
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      width: (MediaQuery.sizeOf(context).width - 48) / 2,
                      label: '완료',
                      size: AppButtonSize.small,
                      onPressed: widget.selectedDate == null
                          ? null
                          : widget.onConfirm,
                      state: widget.selectedDate == null
                          ? AppButtonState.disabled
                          : AppButtonState.normal,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CalendarWeekHeader extends StatelessWidget {
  const _CalendarWeekHeader();

  static const _weekdays = ['일', '월', '화', '수', '목', '금', '토'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final weekday in _weekdays)
          Expanded(
            child: Center(
              child: Text(
                weekday,
                style: AppTextStyles.title14Regular.copyWith(
                  color: weekday == '일' ? AppColors.red500 : AppColors.gray400,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.month,
    required this.closedDays,
    required this.existingDates,
    required this.selectedDate,
    required this.onDateChanged,
  });
  final DateTime month;
  final Set<SellerClosedDay> closedDays;
  final List<DateTime> existingDates;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateChanged;

  @override
  Widget build(BuildContext context) {
    final start = DateTime(month.year, month.month, 1 - month.weekday % 7);
    return Column(
      children: [
        for (var week = 0; week < 6; week++)
          SizedBox(
            height: 44,
            child: Row(
              children: [
                for (var day = 0; day < 7; day++)
                  Expanded(
                    child: _cell(
                      DateTime(
                        start.year,
                        start.month,
                        start.day + week * 7 + day,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cell(DateTime date) {
    final enabled =
        date.month == month.month &&
        !closedDays.contains(SellerClosedDay.values[date.weekday - 1]) &&
        !existingDates.any((d) => DateUtils.isSameDay(d, date));
    return _CalendarDayCell(
      number: date.day,
      enabled: enabled,
      selected: DateUtils.isSameDay(selectedDate, date),
      onTap: () => onDateChanged(date),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.number,
    required this.enabled,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final bool enabled;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Center(
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary200 : Colors.transparent,
            borderRadius: BorderRadius.circular(50),
          ),
          child: Text(
            '$number',
            style: AppTextStyles.title14Medium.copyWith(
              color: selected
                  ? AppColors.primary500
                  : enabled
                  ? AppColors.gray600
                  : AppColors.gray200,
            ),
          ),
        ),
      ),
    );
  }
}

String _dayLabels(Set<SellerClosedDay> selectedDays) {
  return SellerClosedDay.values
      .where(selectedDays.contains)
      .map((day) => day.label)
      .join(', ');
}

List<String> _timesFor(SellerReservationTimeField field) {
  return _minutesFor(field)
      .map((minute) => '${_twoDigits(minute ~/ 60)}:${_twoDigits(minute % 60)}')
      .toList();
}

List<int> _minutesFor(SellerReservationTimeField field) {
  return List.generate(24, (hour) => hour * 60);
}

String _timeLabel(
  int? minute, {
  required String placeholder,
  bool nextDay = false,
}) {
  if (minute == null) {
    return placeholder;
  }

  final displayMinute = minute % (24 * 60);
  final label =
      '${_twoDigits(displayMinute ~/ 60)}:${_twoDigits(displayMinute % 60)}';

  return nextDay ? '다음날 $label' : label;
}

String _temporaryDateLabel(DateTime date) {
  const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
  final weekday = weekdays[date.weekday - 1];
  return '${date.year}-${_twoDigits(date.month)}-${_twoDigits(date.day)}($weekday)';
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');

class _Division extends StatelessWidget {
  const _Division();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      height: 8,
      child: ColoredBox(color: AppColors.gray50),
    );
  }
}

class _SettingsSectionHeading extends StatelessWidget {
  const _SettingsSectionHeading({
    required this.title,
    required this.description,
  });
  final String title;
  final String description;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: MediaQuery.sizeOf(context).width - 40,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.title18SemiBold.copyWith(
            color: AppColors.gray900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: AppTextStyles.body12Regular.copyWith(color: AppColors.gray600),
        ),
        const SizedBox(height: 20),
        const Divider(height: 1, color: AppColors.gray50),
      ],
    ),
  );
}

class SellerReservationTimeSummary extends StatelessWidget {
  const SellerReservationTimeSummary({
    super.key,
    required this.closedDays,
    required this.slotsByDay,
  });
  final Set<SellerClosedDay> closedDays;
  final Map<SellerClosedDay, List<SellerReservationTimeSlot>> slotsByDay;

  String _ranges(
    SellerClosedDay day,
  ) => (slotsByDay[day] ?? const <SellerReservationTimeSlot>[])
      .where((slot) => slot.startMinute != null && slot.endMinute != null)
      .map(
        (slot) =>
            '${_timeLabel(slot.startMinute, placeholder: '')} ~ ${_timeLabel(slot.endMinute, placeholder: '', nextDay: slot.endMinute! >= 1440 || slot.endMinute! <= slot.startMinute!)}',
      )
      .join('\n');

  @override
  Widget build(BuildContext context) {
    final days = SellerClosedDay.values
        .where((day) => !closedDays.contains(day))
        .toList();
    final configured = days.where((day) => _ranges(day).isNotEmpty).toList();
    if (configured.isEmpty) return const SizedBox.shrink();
    final same =
        configured.length == days.length &&
        days.every((day) => _ranges(day) == _ranges(days.first));
    return SizedBox(
      width: MediaQuery.sizeOf(context).width - 40,
      child: Column(
        children: [
          if (same)
            _row('휴무일 제외 모든 요일', _ranges(days.first))
          else
            for (final day in configured) _row('${day.label}요일', _ranges(day)),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: AppColors.baseWhite,
      border: Border.all(color: AppColors.coolGray200),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Text(
          label,
          style: AppTextStyles.body12Medium.copyWith(color: AppColors.gray700),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTextStyles.body12SemiBold.copyWith(
              color: AppColors.primary500,
            ),
          ),
        ),
      ],
    ),
  );
}
