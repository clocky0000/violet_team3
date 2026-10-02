import '../../core/widgets/timetable_geometry.dart';
import 'seller_operating_hours.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/dropdown_option.dart';
import '../../core/widgets/dropdown_option_list.dart';
import '../../core/widgets/dropdown_filter.dart';
import '../../core/widgets/dropdown_filter_list.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/nav_bar_bottom.dart';
import '../../core/widgets/question_list_card.dart';
import '../../core/widgets/tap_menu.dart';
import '../../core/widgets/time_table_card.dart';
import '../../core/widgets/state_badge.dart';
import 'seller_api.dart';

enum SellerScheduleViewType { day, week }

class SellerMainContent extends StatelessWidget {
  const SellerMainContent({
    super.key,
    this.operatingHours,
    this.scheduleUnavailable = false,
    this.timeInterval = 15,
    required this.days,
    required this.bookings,
    required this.questions,
    required this.viewType,
    required this.dropdownOpen,
    required this.selectedDayIndex,
    required this.questionDropdownOpen,
    required this.questionFilterStatus,
    required this.weekScrollController,
    required this.onViewTypeTap,
    required this.onViewTypeChanged,
    required this.onTabChanged,
    required this.onQuestionFilterTap,
    required this.onQuestionFilterChanged,
    required this.onDayTap,
    required this.onWeekScrolled,
    required this.onBookingTap,
    required this.onQuestionTap,
    required this.onBottomNavChanged,
    this.selectedTabIndex = 0,
  });

  final bool scheduleUnavailable;
  final List<SellerScheduleDay> days;
  final List<SellerScheduleBooking> bookings;
  final List<SellerQuestionApplication> questions;
  final SellerScheduleViewType viewType;
  final bool dropdownOpen;
  final bool questionDropdownOpen;
  final int selectedDayIndex;
  final int selectedTabIndex;
  final DropdownFilterStatus questionFilterStatus;
  final ScrollController weekScrollController;
  final VoidCallback onViewTypeTap;
  final ValueChanged<SellerScheduleViewType> onViewTypeChanged;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onQuestionFilterTap;
  final ValueChanged<DropdownFilterStatus> onQuestionFilterChanged;
  final ValueChanged<int> onDayTap;
  final VoidCallback onWeekScrolled;
  final ValueChanged<SellerScheduleBooking> onBookingTap;
  final ValueChanged<SellerQuestionApplication> onQuestionTap;
  final ValueChanged<BottomNavTab> onBottomNavChanged;

  final int timeInterval;

  final SellerOperatingHours? operatingHours;

  @override
  Widget build(BuildContext context) {
    final safeSelectedDayIndex = days.isEmpty
        ? selectedDayIndex
        : selectedDayIndex.clamp(0, days.length - 1);

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 84),
          child: Column(
            children: [
              const SellerMockStatusBar(),
              const SizedBox(height: 16),
              SellerScheduleCalendar(
                days: days,
                selectedDayIndex: safeSelectedDayIndex,
                viewType: viewType,
                dropdownOpen: dropdownOpen,
                weekHighlight:
                    selectedTabIndex == 1 &&
                    viewType == SellerScheduleViewType.week,
                onViewTypeTap: onViewTypeTap,
                onViewTypeChanged: onViewTypeChanged,
                onDayTap: onDayTap,
              ),
              const SizedBox(height: 10),
              TapMenu(
                width: double.infinity,
                labels: const ['시간제', '질문제'],
                selectedIndex: selectedTabIndex,
                onChanged: onTabChanged,
              ),
              const SizedBox(height: 18),
              if (selectedTabIndex == 0)
                scheduleUnavailable
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('시간표를 불러오지 못했습니다. 잠시 후 다시 접속해 주세요.'),
                      )
                    : viewType == SellerScheduleViewType.day
                    ? SellerDayTimeTable(
                        operatingHours: operatingHours,
                        timeInterval: timeInterval,
                        bookings: bookings,
                        selectedDayIndex: safeSelectedDayIndex,
                        onBookingTap: onBookingTap,
                      )
                    : SellerWeekTimeTable(
                        operatingHours: operatingHours,
                        timeInterval: timeInterval,
                        bookings: bookings,
                        controller: weekScrollController,
                        onScrolled: onWeekScrolled,
                        onBookingTap: onBookingTap,
                      )
              else
                SellerQuestionListSection(
                  questions: questions,
                  viewType: viewType,
                  filterStatus: questionFilterStatus,
                  dropdownOpen: questionDropdownOpen,
                  onFilterTap: onQuestionFilterTap,
                  onFilterChanged: onQuestionFilterChanged,
                  onQuestionTap: onQuestionTap,
                ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: NavBarBottom(
            width: double.infinity,
            selectedTab: BottomNavTab.counsel,
            alarm: true,
            onChanged: onBottomNavChanged,
          ),
        ),
      ],
    );
  }
}

class SellerScheduleCalendar extends StatelessWidget {
  const SellerScheduleCalendar({
    super.key,
    required this.days,
    required this.selectedDayIndex,
    required this.viewType,
    required this.dropdownOpen,
    required this.weekHighlight,
    required this.onViewTypeTap,
    required this.onViewTypeChanged,
    required this.onDayTap,
  });

  final List<SellerScheduleDay> days;
  final int selectedDayIndex;
  final SellerScheduleViewType viewType;
  final bool dropdownOpen;
  final bool weekHighlight;
  final VoidCallback onViewTypeTap;
  final ValueChanged<SellerScheduleViewType> onViewTypeChanged;
  final ValueChanged<int> onDayTap;

  @override
  Widget build(BuildContext context) {
    final selectedDay = days.elementAtOrNull(selectedDayIndex);
    final monthLabel = selectedDay?.monthLabel ?? '${DateTime.now().month}월';

    return SizedBox(
      width: MediaQuery.sizeOf(context).width - 40,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            children: [
              SizedBox(
                height: 28,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    Expanded(
                      child: Center(
                        child: Text(
                          monthLabel,
                          style: AppTextStyles.title18SemiBold.copyWith(
                            color: AppColors.gray900,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: DropdownOption(
                          type: _dropdownType,
                          selected: dropdownOpen,
                          onTap: onViewTypeTap,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 86,
                child: Row(
                  children: [
                    for (var index = 0; index < days.length; index++)
                      Expanded(
                        child: _CalendarDayCell(
                          day: days[index],
                          selected: index == selectedDayIndex,
                          weekHighlight: weekHighlight,
                          isFirst: index == 0,
                          isLast: index == days.length - 1,
                          onTap: () => onDayTap(index),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (dropdownOpen)
            Positioned(
              top: 32,
              right: 0,
              child: DropdownOptionList(
                selectedType: _dropdownType,
                onChanged: (type) {
                  onViewTypeChanged(
                    type == DropdownOptionType.day
                        ? SellerScheduleViewType.day
                        : SellerScheduleViewType.week,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  DropdownOptionType get _dropdownType {
    return viewType == SellerScheduleViewType.day
        ? DropdownOptionType.day
        : DropdownOptionType.week;
  }
}

class SellerDayTimeTable extends StatelessWidget {
  const SellerDayTimeTable({
    super.key,
    this.operatingHours,
    this.timeInterval = 15,
    required this.bookings,
    required this.selectedDayIndex,
    required this.onBookingTap,
  });

  final List<SellerScheduleBooking> bookings;
  final int selectedDayIndex;
  final ValueChanged<SellerScheduleBooking> onBookingTap;

  final int timeInterval;

  final SellerOperatingHours? operatingHours;

  @override
  Widget build(BuildContext context) {
    final dayBookings = bookings.where(
      (booking) => booking.dayIndex == selectedDayIndex,
    );

    return SizedBox(
      width: MediaQuery.sizeOf(context).width - 40,
      height: 4868,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 49,
            top: 0,
            child: _ScheduleGrid(
              width: MediaQuery.sizeOf(context).width - 89,
              height: 4800,
              interval: _gridInterval(timeInterval, dayBookings),
            ),
          ),
          for (final label in _timeLabels)
            Positioned(
              left: 0,
              top: label.top - 8,
              child: Text(
                label.text,
                style: AppTextStyles.body12Medium.copyWith(
                  color: AppColors.gray500,
                ),
              ),
            ),
          ..._closedBands(
            operatingHours,
            selectedDayIndex,
            49,
            MediaQuery.sizeOf(context).width - 89,
          ),
          for (final booking in dayBookings)
            Positioned(
              left: 49,
              top: booking.startMinute == null
                  ? _cardTopForSlot(booking.startSlot)
                  : _topForMinute(booking.startMinute!),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onBookingTap(booking),
                child: TimeTableCard(
                  width: MediaQuery.sizeOf(context).width - 89,
                  status: _statusFrom(booking.status),
                  name: booking.customerName,
                  method: booking.method,
                  durationMinutes: booking.durationMinutes,
                ),
              ),
            ),
          if (selectedDayIndex == 0) const _CurrentTimeIndicator(),
        ],
      ),
    );
  }
}

class SellerWeekTimeTable extends StatelessWidget {
  const SellerWeekTimeTable({
    super.key,
    this.operatingHours,
    this.timeInterval = 15,
    required this.bookings,
    required this.controller,
    required this.onScrolled,
    required this.onBookingTap,
  });

  final List<SellerScheduleBooking> bookings;
  final ScrollController controller;
  final VoidCallback onScrolled;
  final ValueChanged<SellerScheduleBooking> onBookingTap;

  static const double tableWidth = 1730;
  static const double dayWidth = 238;
  static const double gutterWidth = 69;
  static const double sidePadding = 56;

  static const double contentWidth = tableWidth + sidePadding * 2;

  final int timeInterval;

  final SellerOperatingHours? operatingHours;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width - 40,
      height: 4832,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.axis == Axis.horizontal) {
                onScrolled();
              }
              return false;
            },
            child: SingleChildScrollView(
              controller: controller,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: contentWidth,
                height: 4800,
                child: Stack(
                  children: [
                    Positioned(
                      left: sidePadding + gutterWidth,
                      top: 0,
                      child: _ScheduleGrid(
                        interval: _gridInterval(timeInterval, bookings),
                        width: tableWidth - gutterWidth,
                        height: 4800,
                      ),
                    ),
                    for (var index = 1; index <= 7; index++)
                      Positioned(
                        left: sidePadding + gutterWidth + dayWidth * index,
                        top: 0,
                        child: Container(
                          width: 1,
                          height: 4800,
                          color: AppColors.coolGray200,
                        ),
                      ),
                    for (final label in _timeLabels)
                      Positioned(
                        left: sidePadding,
                        top: label.top - 8,
                        child: Text(
                          label.text,
                          style: AppTextStyles.body12Medium.copyWith(
                            color: AppColors.gray500,
                          ),
                        ),
                      ),
                    for (var index = 0; index < 7; index++)
                      ..._closedBands(
                        operatingHours,
                        index,
                        sidePadding + gutterWidth + dayWidth * index,
                        dayWidth,
                      ),
                    for (final booking in bookings)
                      Positioned(
                        left:
                            sidePadding +
                            gutterWidth +
                            dayWidth * booking.dayIndex,
                        top: booking.startMinute == null
                            ? _cardTopForSlot(booking.startSlot)
                            : _topForMinute(booking.startMinute!),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onBookingTap(booking),
                          child: TimeTableCard(
                            status: _statusFrom(booking.status),
                            name: booking.customerName,
                            method: booking.method,
                            durationMinutes: booking.durationMinutes,
                            width: 230,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const _CurrentTimeIndicator(),
        ],
      ),
    );
  }
}

class SellerQuestionListSection extends StatelessWidget {
  const SellerQuestionListSection({
    super.key,
    required this.questions,
    required this.viewType,
    required this.filterStatus,
    required this.dropdownOpen,
    required this.onFilterTap,
    required this.onFilterChanged,
    required this.onQuestionTap,
  });

  final List<SellerQuestionApplication> questions;
  final SellerScheduleViewType viewType;
  final DropdownFilterStatus filterStatus;
  final bool dropdownOpen;
  final VoidCallback onFilterTap;
  final ValueChanged<DropdownFilterStatus> onFilterChanged;
  final ValueChanged<SellerQuestionApplication> onQuestionTap;

  @override
  Widget build(BuildContext context) {
    final filteredQuestions = questions
        .where((question) => _matchesQuestionFilter(question, filterStatus))
        .toList();
    final visibleQuestions = filteredQuestions;
    final totalCount = filteredQuestions.length;

    return SizedBox(
      width: MediaQuery.sizeOf(context).width - 40,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${_questionSectionTitle(filterStatus)} ',
                        ),
                        TextSpan(
                          text: '$totalCount건',
                          style: AppTextStyles.title18SemiBold.copyWith(
                            color: AppColors.primary500,
                          ),
                        ),
                      ],
                    ),
                    style: AppTextStyles.title18SemiBold.copyWith(
                      color: AppColors.gray900,
                    ),
                  ),
                  DropdownFilter(
                    type: DropdownFilterType.answer,
                    status: filterStatus,
                    selected: dropdownOpen,
                    onTap: onFilterTap,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Column(
                children: [
                  for (
                    var index = 0;
                    index < visibleQuestions.length;
                    index++
                  ) ...[
                    QuestionListCard(
                      width: double.infinity,
                      number: index + 1,
                      name: visibleQuestions[index].customerName,
                      questionCount: visibleQuestions[index].questionCount,
                      state: _questionListCardState(
                        visibleQuestions[index].status,
                      ),
                      onTap: () => onQuestionTap(visibleQuestions[index]),
                    ),
                    if (index != visibleQuestions.length - 1)
                      const SizedBox(height: 10),
                  ],
                ],
              ),
              if (viewType == SellerScheduleViewType.week) ...[
                const SizedBox(height: 28),
                const _QuestionPagination(),
              ],
            ],
          ),
          if (dropdownOpen)
            Positioned(
              top: 26,
              right: 0,
              child: DropdownFilterList(
                type: DropdownFilterType.answer,
                selectedStatus: filterStatus,
                onChanged: onFilterChanged,
              ),
            ),
        ],
      ),
    );
  }
}

bool _matchesQuestionFilter(
  SellerQuestionApplication question,
  DropdownFilterStatus filterStatus,
) {
  return switch (filterStatus) {
    DropdownFilterStatus.waiting =>
      question.status == 'waiting' || question.status == 'confirmed',
    DropdownFilterStatus.complete => question.status == 'complete',
    DropdownFilterStatus.cancelRequested =>
      question.status == 'cancelRequested',
  };
}

String _questionSectionTitle(DropdownFilterStatus filterStatus) {
  return switch (filterStatus) {
    DropdownFilterStatus.waiting => '질문제 상담',
    DropdownFilterStatus.complete => '답변 완료',
    DropdownFilterStatus.cancelRequested => '취소 요청',
  };
}

QuestionListCardState _questionListCardState(String status) {
  return status == 'cancelRequested'
      ? QuestionListCardState.cancel
      : QuestionListCardState.normal;
}

class _QuestionPagination extends StatelessWidget {
  const _QuestionPagination();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Transform.rotate(
          angle: math.pi,
          child: AppIcon(
            name: AppIconName.chevronForward,
            size: 12,
            color: AppColors.gray500,
          ),
        ),
        const SizedBox(width: 16),
        Text(
          '1',
          style: AppTextStyles.body12SemiBold.copyWith(
            color: AppColors.primary500,
          ),
        ),
        const SizedBox(width: 16),
        Text(
          '2',
          style: AppTextStyles.body12Regular.copyWith(color: AppColors.gray300),
        ),
        const SizedBox(width: 16),
        AppIcon(
          name: AppIconName.chevronForward,
          size: 12,
          color: AppColors.gray500,
        ),
      ],
    );
  }
}

class SellerMockStatusBar extends StatelessWidget {
  const SellerMockStatusBar({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.day,
    required this.selected,
    required this.weekHighlight,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  final SellerScheduleDay day;
  final bool selected;
  final bool weekHighlight;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            day.weekday,
            style: AppTextStyles.title14Regular.copyWith(
              color: selected ? AppColors.primary500 : AppColors.gray300,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: weekHighlight ? double.infinity : 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _dateBackgroundColor,
              shape: weekHighlight ? BoxShape.rectangle : BoxShape.circle,
              borderRadius: weekHighlight
                  ? BorderRadius.horizontal(
                      left: isFirst ? const Radius.circular(8) : Radius.zero,
                      right: isLast ? const Radius.circular(8) : Radius.zero,
                    )
                  : null,
            ),
            child: Text(
              '${day.day}',
              style:
                  (selected || weekHighlight
                          ? AppTextStyles.title14SemiBold
                          : AppTextStyles.title14Medium)
                      .copyWith(
                        color: selected
                            ? AppColors.primary500
                            : weekHighlight
                            ? AppColors.gray500
                            : AppColors.gray400,
                      ),
            ),
          ),
        ],
      ),
    );
  }

  Color get _dateBackgroundColor {
    if (weekHighlight) {
      return AppColors.primary100;
    }
    return selected ? AppColors.primary200 : Colors.transparent;
  }
}

class _ScheduleGrid extends StatelessWidget {
  const _ScheduleGrid({
    required this.width,
    required this.height,
    required this.interval,
  });

  final int interval;

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _ScheduleGridPainter(width: width, interval: interval),
      ),
    );
  }
}

class _ScheduleGridPainter extends CustomPainter {
  const _ScheduleGridPainter({required this.width, required this.interval});

  final int interval;

  final double width;

  List<double> get _linePositions => [
    for (var minute = 0; minute <= 1440; minute += interval > 0 ? interval : 15)
      _topForMinute(minute),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final solidPaint = Paint()
      ..color = AppColors.gray200
      ..strokeWidth = 1;
    final dashedPaint = Paint()
      ..color = AppColors.coolGray200
      ..strokeWidth = 1;

    for (final y in _linePositions) {
      if (y > size.height) {
        continue;
      }
      if (_isFullHourLine(y)) {
        canvas.drawLine(Offset(0, y), Offset(width, y), solidPaint);
      } else {
        _drawDashedLine(canvas, y, dashedPaint);
      }
    }
  }

  bool _isFullHourLine(double y) => (y / 200 - (y / 200).round()).abs() < 0.001;

  void _drawDashedLine(Canvas canvas, double y, Paint paint) {
    const dashWidth = 8.0;
    const dashGap = 6.0;
    var x = 0.0;

    while (x < width) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dashWidth, width), y),
        paint,
      );
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _ScheduleGridPainter oldDelegate) {
    return oldDelegate.width != width || oldDelegate.interval != interval;
  }
}

class _OutsideTimeLabel extends StatelessWidget {
  const _OutsideTimeLabel({required this.label, required this.time});

  final String label;
  final String time;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.body12SemiBold.copyWith(
              color: AppColors.gray500,
            ),
          ),
          Text(
            time,
            textAlign: TextAlign.center,
            style: AppTextStyles.body12Regular.copyWith(
              color: AppColors.gray300,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentTimeIndicator extends StatelessWidget {
  const _CurrentTimeIndicator();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DateTime>(
      stream: Stream.periodic(
        const Duration(minutes: 1),
        (_) => DateTime.now(),
      ),
      initialData: DateTime.now(),
      builder: (context, snapshot) {
        final now = snapshot.data ?? DateTime.now();
        return Positioned(
          left: 0,
          top: _currentTimeTop(now),
          child: _CurrentTimeLine(
            label:
                '${now.hour.toString().padLeft(2, '0')}:'
                '${now.minute.toString().padLeft(2, '0')}',
          ),
        );
      },
    );
  }
}

class _CurrentTimeLine extends StatelessWidget {
  const _CurrentTimeLine({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width - 40,
      height: 24,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary500,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Text(
              label,
              style: AppTextStyles.caption10Medium.copyWith(
                color: AppColors.baseWhite,
              ),
            ),
          ),
          Expanded(child: Container(height: 1.5, color: AppColors.primary500)),
        ],
      ),
    );
  }
}

double _currentTimeTop(DateTime time) =>
    _topForMinute(time.hour * 60 + time.minute) - 12;

class _TimeLabel {
  const _TimeLabel(this.text, this.top);

  final String text;
  final double top;
}

final _timeLabels = [
  for (var minute = 0; minute <= 1440; minute += 30)
    _TimeLabel(
      '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}',
      _topForMinute(minute),
    ),
];

double _cardTopForSlot(int slot) => _topForSlot(slot);

double _topForSlot(int slot) => _topForMinute(_minuteForSlot(slot));

int _minuteForSlot(int slot) => slot <= 4 ? slot * 15 : 1200 + (slot - 5) * 15;

ReservationStatus _statusFrom(String status) {
  return switch (status) {
    'confirmed' => ReservationStatus.confirmed,
    'waiting' => ReservationStatus.waiting,
    'cancelRequested' => ReservationStatus.cancelRequested,
    _ => ReservationStatus.complete,
  };
}

double _topForMinute(int minute) => TimetableGeometry.position(minute);

int _gridInterval(int configured, Iterable<SellerScheduleBooking> bookings) =>
    TimetableGeometry.gridInterval(configured, [
      for (final booking in bookings) ...[
        booking.startMinute ?? _minuteForSlot(booking.startSlot),
        (booking.startMinute ?? _minuteForSlot(booking.startSlot)) +
            booking.durationMinutes,
      ],
    ]);

List<Widget> _closedBands(
  SellerOperatingHours? hours,
  int dayIndex,
  double left,
  double width,
) {
  if (hours == null) return [];
  final now = DateTime.now();
  final date = DateTime(now.year, now.month, now.day + dayIndex);
  return [
    for (final range in hours.closedRanges(date))
      Positioned(
        left: left,
        top: _topForMinute(range.$1),
        width: width,
        height: _topForMinute(range.$2 - range.$1),
        child: ColoredBox(
          color: AppColors.baseWhite,
          child: range.$2 - range.$1 >= 30
              ? Align(
                  alignment: Alignment.center,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _OutsideTimeLabel(
                      label: '운영 시간 외',
                      time:
                          '${_clockLabel(range.$1)} - ${_clockLabel(range.$2)}',
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
  ];
}

String _clockLabel(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';
