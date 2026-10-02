import 'seller_operating_hours.dart';
import 'available_time_settings/seller_available_time_settings_api.dart';
import '../../core/api/api_client.dart';
import 'package:flutter/material.dart';

import '../../core/router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/dropdown_filter.dart';
import '../../core/widgets/nav_bar_bottom.dart';
import 'seller_api.dart';
import 'seller_components.dart';

class SellerScreen extends StatefulWidget {
  const SellerScreen({super.key});

  @override
  State<SellerScreen> createState() => _SellerScreenState();
}

class _SellerScreenState extends State<SellerScreen> {
  final SellerApi _api = SellerApi();
  final ScrollController _weekScrollController = ScrollController();

  late Future<List<Object>> _dashboardData = _loadDashboard();
  final DateTime _calendarStart = DateUtils.dateOnly(DateTime.now());

  Future<List<Object>> _loadDashboard() => Future.wait<Object>([
    _api.fetchScheduleDays(),
    _emptyOnError(_api.fetchScheduleBookings()),
    _emptyOnError(
      _api.fetchQuestionApplications(
        fromDate: _viewType == SellerScheduleViewType.day
            ? _calendarStart.add(Duration(days: _selectedDayIndex))
            : _calendarStart,
        toDate: _viewType == SellerScheduleViewType.day
            ? _calendarStart.add(Duration(days: _selectedDayIndex))
            : _calendarStart.add(const Duration(days: 6)),
      ),
    ),
    ApiClient().getJson(
      '/api/seller/me/availability/slot-interval',
      authenticated: true,
    ),
    SellerAvailableTimeSettingsApi().fetchReservationTimeSettings(),
    SellerAvailableTimeSettingsApi().fetchClosedDaySettings(),
  ]);

  var _viewType = SellerScheduleViewType.day;
  var _dropdownOpen = false;
  var _questionDropdownOpen = false;
  var _questionFilterStatus = DropdownFilterStatus.waiting;
  var _selectedDayIndex = 0;
  var _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.baseWhite,
      body: FutureBuilder<List<Object>>(
        future: _dashboardData,
        builder: (context, snapshot) {
          final days =
              snapshot.data?.firstOrNull as List<SellerScheduleDay>? ??
              List.generate(7, (index) {
                final now = DateTime.now();
                final date = DateTime(now.year, now.month, now.day + index);
                return SellerScheduleDay(
                  weekday: index == 0
                      ? '오늘'
                      : ['월', '화', '수', '목', '금', '토', '일'][date.weekday - 1],
                  day: date.day,
                  month: date.month,
                  isToday: index == 0,
                );
              });
          final bookings =
              snapshot.data?.elementAtOrNull(1)
                  as List<SellerScheduleBooking>? ??
              const <SellerScheduleBooking>[];
          final questions =
              (snapshot.connectionState == ConnectionState.done
                          ? snapshot.data
                          : null)
                      ?.elementAtOrNull(2)
                  as List<SellerQuestionApplication>? ??
              const <SellerQuestionApplication>[];

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: double.infinity),
              child: SizedBox.expand(
                child: ColoredBox(
                  color: AppColors.baseWhite,
                  child: SellerMainContent(
                    scheduleUnavailable: !snapshot.hasData,
                    operatingHours: snapshot.hasData
                        ? SellerOperatingHours(
                            snapshot.data![4] as SellerReservationTimeSettings,
                            snapshot.data![5] as SellerClosedDaySettings,
                          )
                        : null,
                    timeInterval:
                        (snapshot.data?.elementAtOrNull(3)
                                as Map<String, dynamic>?)?['slotIntervalMin']
                            as int? ??
                        15,
                    days: days,
                    bookings: bookings,
                    questions: questions,
                    viewType: _viewType,
                    dropdownOpen: _dropdownOpen,
                    selectedDayIndex: _selectedDayIndex,
                    selectedTabIndex: _selectedTabIndex,
                    questionDropdownOpen: _questionDropdownOpen,
                    questionFilterStatus: _questionFilterStatus,
                    weekScrollController: _weekScrollController,
                    onViewTypeTap: () {
                      setState(() {
                        _dropdownOpen = !_dropdownOpen;
                        _questionDropdownOpen = false;
                      });
                    },
                    onViewTypeChanged: _handleViewTypeChanged,
                    onTabChanged: (index) {
                      setState(() {
                        _selectedTabIndex = index;
                        _dropdownOpen = false;
                        _questionDropdownOpen = false;
                      });
                    },
                    onQuestionFilterTap: () {
                      setState(() {
                        _questionDropdownOpen = !_questionDropdownOpen;
                        _dropdownOpen = false;
                      });
                    },
                    onQuestionFilterChanged: (status) {
                      setState(() {
                        _questionFilterStatus = status;
                        _questionDropdownOpen = false;
                      });
                    },
                    onDayTap: (index) {
                      setState(() {
                        _selectedDayIndex = index;
                        if (_viewType == SellerScheduleViewType.day) {
                          _reloadDashboard();
                        }
                        _dropdownOpen = false;
                        _questionDropdownOpen = false;
                      });
                      _scrollWeekToDay(index);
                    },
                    onWeekScrolled: _syncDayWithWeekScroll,
                    onBookingTap: (booking) async {
                      if (booking.status == 'cancelRequested') {
                        await Navigator.of(context).pushNamed(
                          AppRoutes.sellerCancelRequestDetail,
                          arguments: booking,
                        );
                        if (mounted) {
                          setState(_reloadDashboard);
                        }
                        return;
                      }

                      Navigator.of(context).pushNamed(
                        AppRoutes.sellerConsultDetail,
                        arguments: booking,
                      );
                    },
                    onQuestionTap: (application) async {
                      if (application.status == 'cancelRequested') {
                        await Navigator.of(context).pushNamed(
                          AppRoutes.sellerCancelRequestDetail,
                          arguments: application,
                        );
                        if (mounted) {
                          setState(_reloadDashboard);
                        }
                        return;
                      }

                      Navigator.of(context).pushNamed(
                        AppRoutes.sellerQuestionDetail,
                        arguments: application,
                      );
                    },
                    onBottomNavChanged: (tab) {
                      if (tab == BottomNavTab.application) {
                        Navigator.of(
                          context,
                        ).pushReplacementNamed(AppRoutes.sellerApplications);
                      }
                      if (tab == BottomNavTab.management) {
                        Navigator.of(
                          context,
                        ).pushReplacementNamed(AppRoutes.sellerManagement);
                      }
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _reloadDashboard() {
    _dashboardData = _loadDashboard();
    // FutureBuilder attaches on the next frame. Keep early request failures
    // handled until then; it still receives the original future and error.
    _dashboardData.ignore();
  }

  Future<List<T>> _emptyOnError<T>(Future<List<T>> future) async {
    try {
      return await future;
    } catch (_) {
      return <T>[];
    }
  }

  @override
  void dispose() {
    _weekScrollController.dispose();
    super.dispose();
  }

  void _handleViewTypeChanged(SellerScheduleViewType viewType) {
    setState(() {
      _viewType = viewType;
      _reloadDashboard();
      _dropdownOpen = false;
      _questionDropdownOpen = false;
    });

    if (viewType == SellerScheduleViewType.week) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollWeekToDay(_selectedDayIndex, jump: true);
      });
    }
  }

  void _scrollWeekToDay(int index, {bool jump = false}) {
    if (_viewType != SellerScheduleViewType.week ||
        !_weekScrollController.hasClients) {
      return;
    }

    const viewportWidth = 335.0;
    const gutterWidth = SellerWeekTimeTable.gutterWidth;
    const dayWidth = SellerWeekTimeTable.dayWidth;
    const sidePadding = SellerWeekTimeTable.sidePadding;
    final target =
        sidePadding +
        gutterWidth +
        dayWidth * index +
        dayWidth / 2 -
        viewportWidth / 2;
    final maxScroll = _weekScrollController.position.maxScrollExtent;
    final offset = target.clamp(0.0, maxScroll);

    if (jump) {
      _weekScrollController.jumpTo(offset);
      return;
    }

    _weekScrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  void _syncDayWithWeekScroll() {
    if (_viewType != SellerScheduleViewType.week ||
        !_weekScrollController.hasClients) {
      return;
    }

    const viewportWidth = 335.0;
    const gutterWidth = SellerWeekTimeTable.gutterWidth;
    const dayWidth = SellerWeekTimeTable.dayWidth;
    const sidePadding = SellerWeekTimeTable.sidePadding;
    final center = _weekScrollController.offset + viewportWidth / 2;
    final nextIndex = ((center - sidePadding - gutterWidth) / dayWidth)
        .round()
        .clamp(0, 6);

    if (nextIndex != _selectedDayIndex) {
      setState(() => _selectedDayIndex = nextIndex);
    }
  }
}
