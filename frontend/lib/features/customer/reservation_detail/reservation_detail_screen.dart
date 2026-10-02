import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../time_booking/time_booking_api.dart';
import '../question_booking/question_booking_api.dart';
import '../question_booking/question_booking_components.dart';
import '../time_booking/time_booking_components.dart';
import 'reservation_detail_api.dart';
import 'reservation_detail_components.dart';

class ReservationDetailScreen extends StatefulWidget {
  const ReservationDetailScreen({
    super.key,
    this.initialStatus = ReservationDetailStatus.pendingApproval,
  });

  final ReservationDetailStatus initialStatus;

  @override
  State<ReservationDetailScreen> createState() =>
      _ReservationDetailScreenState();
}

class _ReservationDetailScreenState extends State<ReservationDetailScreen> {
  final ReservationDetailApi _api = ReservationDetailApi();
  final TimeBookingApi _timeBookingApi = TimeBookingApi();
  final TextEditingController _cancelReasonController = TextEditingController();

  late final Future<ReservationDetail> _detail = _api.fetchReservation();
  late final Future<ReservationRefundInfo?> _refundInfo = _api
      .fetchRefundInfo();
  late final Future<List<BookingDateOption>> _dates = _timeBookingApi
      .fetchDateOptions();
  Future<List<Object>>? _timeScheduleData;
  bool _savingTimeSchedule = false;
  late var _status = widget.initialStatus;
  ReservationWarningType? _warningType;
  var _showsCancelRequestSheet = false;
  var _showsCancelRequestCompleteSheet = false;
  var _showsCancelCompleteSheet = false;
  var _isChangingSchedule = false;
  var _showsTimeChangeCompleteSheet = false;
  var _draftSelectedDateIndex = 0;
  int? _draftSelectedTimeIndex;
  ReservationScheduleInfo? _changedSchedule;
  var _loaded = false;
  bool _savingQuestionDate = false;
  late final _questionDates = QuestionBookingApi().fetchDateOptions();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _hasModalOverlay
          ? AppColors.black.withValues(alpha: 0.5)
          : AppColors.baseWhite,
      body: FutureBuilder<ReservationDetail>(
        future: _detail,
        builder: (context, snapshot) {
          final detail = snapshot.data;
          if (snapshot.hasError) {
            return Center(
              child: SizedBox(
          width: double.infinity,
                child: SizedBox.expand(
                  child: ColoredBox(
                    color: AppColors.baseWhite,
                    child: Column(
                      children: [
                        ReservationDetailHeader(onBack: _handleBack),
                        const Expanded(
                          child: Center(child: Text('예약 정보를 불러오지 못했습니다.')),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          if (detail == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasData && !_loaded) {
            _status = detail.status;
            _loaded = true;
          }
          final visibleDetail = ReservationDetail(
            status: _status,
            product: detail.product,
            schedule: _changedSchedule ?? detail.schedule,
            customer: detail.customer,
          );

          if (_isChangingSchedule) {
            return _buildScheduleChangeFlow(visibleDetail);
          }

          return Center(
            child: SizedBox(
          width: double.infinity,
              child: SizedBox.expand(
                child: ColoredBox(
                  color: AppColors.baseWhite,
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          children: [
                            ReservationDetailHeader(onBack: _handleBack),
                            FutureBuilder<ReservationRefundInfo?>(
                              future: _refundInfo,
                              builder: (context, refundSnapshot) {
                                return ReservationDetailContent(
                                  detail: visibleDetail,
                                  refundInfo: refundSnapshot.data,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: ReservationDetailBottomBar(
                          status: _status,
                          onCancelTap: () {
                            setState(
                              () =>
                                  _warningType = ReservationWarningType.cancel,
                            );
                          },
                          onTimeChangeTap: () {
                            setState(
                              () => _warningType =
                                  ReservationWarningType.timeChange,
                            );
                          },
                          onRefundRequestTap: () {
                            setState(() => _showsCancelRequestSheet = true);
                          },
                        ),
                      ),
                      if (_warningType != null)
                        _warningType == ReservationWarningType.timeChange
                            ? ReservationTimeChangeConfirmSheet(
                                onClose: _closeWarning,
                                onConfirm: _handleWarningConfirm,
                              )
                            : ReservationWarningSheet(
                                type: _warningType!,
                                onClose: _closeWarning,
                                onConfirm: _handleWarningConfirm,
                              ),
                      if (_showsCancelRequestSheet)
                        ReservationCancelRequestSheet(
                          reasonController: _cancelReasonController,
                          onClose: _closeCancelRequestSheet,
                          onChanged: (_) => setState(() {}),
                          onSubmit: _handleCancelRequestSubmit,
                        ),
                      if (_showsCancelRequestCompleteSheet)
                        ReservationCancelRequestCompleteSheet(
                          onConfirm: _handleCancelRequestCompleteConfirm,
                        ),
                      if (_showsCancelCompleteSheet)
                        ReservationCancelCompleteSheet(
                          refundAmount: visibleDetail.product.price,
                          onConfirm: _handleCancelCompleteConfirm,
                        ),
                      if (_showsTimeChangeCompleteSheet)
                        ReservationTimeChangeCompleteSheet(
                          onConfirm: _handleTimeChangeCompleteConfirm,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _cancelReasonController.dispose();
    super.dispose();
  }

  bool get _hasModalOverlay {
    return _warningType != null ||
        _showsCancelRequestSheet ||
        _showsCancelRequestCompleteSheet ||
        _showsCancelCompleteSheet ||
        _showsTimeChangeCompleteSheet;
  }

  void _handleBack() {
    if (_isChangingSchedule) {
      setState(() => _isChangingSchedule = false);
      return;
    }
    if (_showsTimeChangeCompleteSheet) {
      _handleTimeChangeCompleteConfirm();
      return;
    }
    if (_showsCancelCompleteSheet) {
      _handleCancelCompleteConfirm();
      return;
    }
    if (_showsCancelRequestCompleteSheet) {
      _handleCancelRequestCompleteConfirm();
      return;
    }
    if (_showsCancelRequestSheet) {
      _closeCancelRequestSheet();
      return;
    }
    if (_warningType != null) {
      _closeWarning();
      return;
    }
    Navigator.of(context).pop();
  }

  void _closeWarning() {
    setState(() => _warningType = null);
  }

  Future<void> _handleWarningConfirm() async {
    if (_warningType == ReservationWarningType.timeChange) {
      setState(() {
        _warningType = null;
        _isChangingSchedule = true;
      });
      return;
    }
    if (_warningType == ReservationWarningType.cancel) {
      try {
        await _api.cancel();
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error.toString())));
        }
        return;
      }
      if (!mounted) return;
      setState(() {
        _warningType = null;
        _showsCancelCompleteSheet = true;
      });
      return;
    }
    _closeWarning();
  }

  void _closeCancelRequestSheet() {
    setState(() => _showsCancelRequestSheet = false);
  }

  Future<void> _handleCancelRequestSubmit() async {
    try {
      await _api.requestReservationRefund(
        reason: _cancelReasonController.text.trim().isEmpty
            ? '고객 취소 요청'
            : _cancelReasonController.text.trim(),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
      return;
    }
    if (!mounted) return;

    setState(() {
      _showsCancelRequestSheet = false;
      _showsCancelRequestCompleteSheet = true;
    });
  }

  void _handleCancelRequestCompleteConfirm() {
    setState(() {
      _showsCancelRequestCompleteSheet = false;
      _status = ReservationDetailStatus.cancelRequested;
    });
  }

  void _handleCancelCompleteConfirm() {
    setState(() {
      _showsCancelCompleteSheet = false;
      _status = ReservationDetailStatus.canceled;
    });
  }

  Widget _buildScheduleChangeFlow(ReservationDetail detail) {
    if (detail.product.type.contains('질문')) {
      return _buildQuestionScheduleChange(detail);
    }
    return FutureBuilder<List<Object>>(
      future: _timeScheduleData ??= _loadTimeSchedule(detail),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done ||
            snapshot.hasError) {
          return Column(
            children: [
              TimeBookingHeader(
                title: '상담 일정 변경',
                currentStep: 2,
                onBack: _handleBack,
              ),
              Expanded(
                child: Center(
                  child: snapshot.hasError
                      ? Text(snapshot.error.toString())
                      : const CircularProgressIndicator(),
                ),
              ),
            ],
          );
        }
        final dates =
            snapshot.data?.elementAtOrNull(0) as List<BookingDateOption>? ??
            const <BookingDateOption>[];
        final timeSlots =
            snapshot.data?.elementAtOrNull(1) as List<BookingTimeSlot>? ??
            const <BookingTimeSlot>[];
        final selectedTimeIndex = _effectiveSelectedTimeIndex(timeSlots);
        final hasSelectedTime =
            selectedTimeIndex != null &&
            dates.isNotEmpty &&
            !_savingTimeSchedule;

        return Center(
          child: SizedBox(
          width: double.infinity,
            child: SizedBox.expand(
              child: ColoredBox(
                color: AppColors.baseWhite,
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 100),
                      child: Column(
                        children: [
                          TimeBookingHeader(
                            title: '상담 일정 변경',
                            currentStep: 2,
                            onBack: _handleBack,
                          ),
                          BookingScheduleContent(
                            dates: dates,
                            selectedDateIndex: dates.isEmpty
                                ? 0
                                : _draftSelectedDateIndex.clamp(
                                    0,
                                    dates.length - 1,
                                  ),
                            timeSlots: timeSlots,
                            selectedTimeIndex: selectedTimeIndex,
                            durationMinutes: int.tryParse(
                              detail.product.duration
                                  .replaceAll('분', '')
                                  .trim(),
                            ),
                            onDateTap: (index) {
                              if (_savingTimeSchedule || !dates[index].available) return;
                              setState(() {
                                _draftSelectedDateIndex = index;
                                _draftSelectedTimeIndex = null;
                                _timeScheduleData = _loadTimeSchedule(detail);
                              });
                            },
                            onTimeTap: (index) {
                              if (_savingTimeSchedule ||
                                  !timeSlots[index].available) {
                                return;
                              }
                              setState(() {
                                _draftSelectedTimeIndex =
                                    selectedTimeIndex == index ? null : index;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: ReservationScheduleChangeBottomBar(
                        enabled: hasSelectedTime,
                        onCancelTap: () {
                          setState(() => _isChangingSchedule = false);
                        },
                        onCompleteTap: hasSelectedTime
                            ? () => _handleScheduleChangeComplete(
                                detail: detail,
                                dates: dates,
                                timeSlots: timeSlots,
                                selectedTimeIndex: selectedTimeIndex,
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuestionScheduleChange(ReservationDetail detail) {
    return Center(
      child: SizedBox(
          width: double.infinity,
        child: FutureBuilder<List<QuestionBookingDateOption>>(
          future: _questionDates,
          builder: (context, snapshot) {
            final dates = snapshot.data ?? [];
            final index = dates.isEmpty
                ? 0
                : _draftSelectedDateIndex.clamp(0, dates.length - 1);
            final enabled =
                dates.isNotEmpty &&
                dates[index].date != null &&
                dates[index].available &&
                !_savingQuestionDate;
            return Column(
              children: [
                TimeBookingHeader(
                  title: '상담 일정 변경',
                  currentStep: 2,
                  onBack: _handleBack,
                ),
                Expanded(
                  child: snapshot.connectionState != ConnectionState.done
                      ? const Center(child: CircularProgressIndicator())
                      : snapshot.hasError
                      ? Center(child: Text(snapshot.error.toString()))
                      : SingleChildScrollView(
                          child: QuestionScheduleContent(
                            dates: dates,
                            selectedDateIndex: index,
                            onDateTap: (value) {
                              if (!_savingQuestionDate &&
                                  dates[value].available) {
                                setState(() => _draftSelectedDateIndex = value);
                              }
                            },
                          ),
                        ),
                ),
                ReservationScheduleChangeBottomBar(
                  enabled: enabled,
                  onCancelTap: () {
                    if (!_savingQuestionDate) {
                      setState(() => _isChangingSchedule = false);
                    }
                  },
                  onCompleteTap: enabled
                      ? () => _saveQuestionDate(detail, dates[index])
                      : null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _saveQuestionDate(
    ReservationDetail detail,
    QuestionBookingDateOption selected,
  ) async {
    if (_savingQuestionDate || selected.date == null || !selected.available) {
      return;
    }
    setState(() => _savingQuestionDate = true);
    try {
      final date = _dateQuery(selected.date!);
      if (detail.status == ReservationDetailStatus.pendingApproval) {
        await _api.changeSchedule(date: date);
      } else {
        await _api.requestTimeChange(
          requestedDate: date,
          reason: '고객 상담 날짜 변경 요청',
        );
      }
      if (!mounted) return;
      final value = selected.date!;
      setState(() {
        if (detail.status == ReservationDetailStatus.pendingApproval) {
          _changedSchedule = ReservationScheduleInfo(
            date:
                '${value.month}월 ${value.day}일 ${['월', '화', '수', '목', '금', '토', '일'][value.weekday - 1]}요일',
            time: detail.schedule.time,
          );
        }
        _isChangingSchedule = false;
        _showsTimeChangeCompleteSheet = true;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _savingQuestionDate = false);
    }
  }

  Future<List<Object>> _loadTimeSchedule(ReservationDetail detail) async {
    final dates = await _dates;
    if (dates.isEmpty) return [dates, <BookingTimeSlot>[]];
    final options = await _timeBookingApi.fetchTimeOptions();
    final duration = int.tryParse(
      detail.product.duration.replaceAll('분', '').trim(),
    );
    final matching = options
        .where(
          (option) =>
              (detail.product.productId == null ||
                  option.productId == detail.product.productId) &&
              (detail.product.productOptionId == null ||
                  option.productOptionId == detail.product.productOptionId) &&
              option.durationMinutes == duration,
        )
        .toList();
    if (matching.length != 1) throw Exception('예약한 상담 상품을 확인할 수 없습니다.');
    final slots = await _timeBookingApi.fetchTimeSlots(
      option: matching.single,
      date: dates[_draftSelectedDateIndex.clamp(0, dates.length - 1)],
    );
    return [dates, slots];
  }

  int? _effectiveSelectedTimeIndex(List<BookingTimeSlot> timeSlots) {
    final index = _draftSelectedTimeIndex;
    return index != null &&
            index >= 0 &&
            index < timeSlots.length &&
            timeSlots[index].available
        ? index
        : null;
  }

  Future<void> _handleScheduleChangeComplete({
    required ReservationDetail detail,
    required List<BookingDateOption> dates,
    required List<BookingTimeSlot> timeSlots,
    required int selectedTimeIndex,
  }) async {
    if (_savingTimeSchedule) return;
    setState(() => _savingTimeSchedule = true);
    final selectedDate = dates.isEmpty
        ? BookingDateOption(
            weekday: '오늘',
            day: DateTime.now().day.toString(),
            date: DateTime.now(),
          )
        : dates[_draftSelectedDateIndex.clamp(0, dates.length - 1)];
    final selectedSlot = timeSlots[selectedTimeIndex];
    final changedSchedule = ReservationScheduleInfo(
      date: _displayDate(selectedDate),
      time: _displayTime(selectedSlot.label),
    );

    try {
      if (detail.status == ReservationDetailStatus.pendingApproval) {
        await _api.changeSchedule(
          date: _dateQuery(
            selectedSlot.startsAt ?? selectedDate.date ?? DateTime.now(),
          ),
          time: detail.product.type.contains('질문') ? null : selectedSlot.label,
        );
      } else {
        await _api.requestTimeChange(
          requestedDate: _dateQuery(selectedDate.date ?? DateTime.now()),
          requestedTime: selectedSlot.label,
        );
      }
    } catch (error) {
      if (mounted) {
        setState(() => _savingTimeSchedule = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
      return;
    }
    if (!mounted) return;

    setState(() {
      _savingTimeSchedule = false;
      _changedSchedule = changedSchedule;
      _status = ReservationDetailStatus.pendingApproval;
      _isChangingSchedule = false;
      _showsTimeChangeCompleteSheet = true;
    });
  }

  void _handleTimeChangeCompleteConfirm() {
    setState(() => _showsTimeChangeCompleteSheet = false);
  }

  String _displayDate(BookingDateOption date) {
    if (date.label case final label? when label.isNotEmpty) {
      return label;
    }
    final value = date.date;
    if (value == null) {
      return '${date.day}일';
    }
    return '${value.month}월 ${value.day}일 ${_weekdayLabel(value)}요일';
  }

  String _displayTime(String value) {
    final parts = value.split(':');
    if (parts.length < 2) {
      return value;
    }
    return '${parts[0]}시 ${parts[1]}분';
  }

  String _dateQuery(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _weekdayLabel(DateTime date) {
    return const ['월', '화', '수', '목', '금', '토', '일'][date.weekday - 1];
  }
}
