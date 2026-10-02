import '../booking_pre_questions.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/router.dart';
import '../payment/payment_flow_screen.dart';
import '../payment/payment_api.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/payment_notice_sheet.dart';
import '../../../core/widgets/booking_inquiry_overlay.dart';
import 'time_booking_api.dart';
import 'time_booking_components.dart';

enum _EditSection { none, product, schedule, info }

class TimeBookingScreen extends StatefulWidget {
  const TimeBookingScreen({super.key, this.api});

  final TimeBookingApi? api;

  static const scrollViewKey = Key('time-booking-scroll-view');

  @override
  State<TimeBookingScreen> createState() => _TimeBookingScreenState();
}

class _TimeBookingScreenState extends State<TimeBookingScreen> {
  late final TimeBookingApi _api = widget.api ?? TimeBookingApi();
  final ScrollController _scrollController = ScrollController();
  final _contactFieldKey = GlobalKey();
  final _noticeFieldKey = GlobalKey();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _contactValueController = TextEditingController();
  final TextEditingController _currentSituationController =
      TextEditingController();
  final TextEditingController _notifyPhoneController = TextEditingController();
  final TextEditingController _topicOtherController = TextEditingController();

  late final Future<List<TimeBookingOption>> _options = _api.fetchTimeOptions();
  late final Future<List<BookingDateOption>> _dates = _api.fetchDateOptions();
  late Future<List<BookingTimeSlot>> _timeSlots = _api.fetchTimeSlots();
  late final Future<BookingInfoFormConfig> _formConfig = _api
      .fetchBookingInfoFormConfig();

  late Future<List<Object>> _data = Future.wait([
    _options,
    _dates,
    _timeSlots,
    _formConfig,
  ]);

  void _reloadSlots(
    List<TimeBookingOption> options,
    List<BookingDateOption> dates,
  ) {
    _selectedTimeIndex = null;
    _timeSlots = _selectedOptionIndex == null || dates.isEmpty
        ? Future.value(<BookingTimeSlot>[])
        : _api.fetchTimeSlots(
            option: options[_selectedOptionIndex!],
            date: dates[_selectedDateIndex],
          );
    _data = Future.wait([_options, _dates, _timeSlots, _formConfig]);
  }

  final Map<int, String> _preAnswers = {};
  List<BookingPreQuestion> _preQuestions = const [];
  bool _currentSituationEnabled = true;
  bool _subjectEnabled = true;
  var _currentStep = 1;
  var _editSection = _EditSection.none;
  var _paymentComplete = false;
  int? _selectedOptionIndex;
  var _selectedDateIndex = 0;
  int? _selectedTimeIndex;
  var _contactMethod = BookingContactMethod.call;
  var _subject = BookingSubject.love;
  var _samePhoneChecked = false;
  var _noticeAgreeChecked = false;
  var _privacyAgreeChecked = false;
  var _isPaying = false;
  var _isPaymentNoticeOpen = false;
  var _showInfoErrors = false;

  @override
  void initState() {
    super.initState();
    for (final controller in _infoControllers) {
      controller.addListener(_handleInfoInputChanged);
    }
  }

  double _inquiryBottom(BuildContext context) => _visibleStep == 3
      ? 16 + MediaQuery.paddingOf(context).bottom
      : _currentStep == 4 && !_isEditing
      ? 128
      : 100;

  double _scrollBottomPadding(BuildContext context) {
    if (_paymentComplete) return 100;
    if (MediaQuery.viewInsetsOf(context).bottom > 0) return 20;
    return _inquiryBottom(context) + 44 + 20;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.baseWhite,
      body: FutureBuilder<List<Object>>(
        future: _data,
        builder: (context, snapshot) {
          final options =
              snapshot.data?.elementAtOrNull(0) as List<TimeBookingOption>? ??
              const <TimeBookingOption>[];
          final dates =
              snapshot.data?.elementAtOrNull(1) as List<BookingDateOption>? ??
              const <BookingDateOption>[];
          final sourceTimeSlots =
              snapshot.data?.elementAtOrNull(2) as List<BookingTimeSlot>? ??
              const <BookingTimeSlot>[];
          final timeSlots = snapshot.connectionState == ConnectionState.done
              ? sourceTimeSlots
              : const <BookingTimeSlot>[];
          final formConfig =
              snapshot.data?.elementAtOrNull(3) as BookingInfoFormConfig? ??
              const BookingInfoFormConfig(
                availableContactMethods: BookingContactMethod.values,
                availableSubjects: [],
              );

          if (formConfig.availableSubjects.isNotEmpty &&
              !formConfig.availableSubjects.contains(_subject)) {
            _subject = formConfig.availableSubjects.first;
          }

          _preQuestions = formConfig.preQuestions;
          _currentSituationEnabled = formConfig.currentSituationEnabled;
          _subjectEnabled = formConfig.availableSubjects.isNotEmpty;
          return Center(
            child: SizedBox(
              width: double.infinity,
              child: SizedBox.expand(
                child: ColoredBox(
                  color: AppColors.baseWhite,
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        padding: EdgeInsets.only(
                          bottom: _scrollBottomPadding(context),
                        ),
                        key: TimeBookingScreen.scrollViewKey,
                        controller: _scrollController,
                        child: Column(
                          children: [
                            TimeBookingHeader(
                              title: _headerTitle,
                              currentStep: _visibleStep,
                              onBack: _handleBack,
                            ),
                            _buildStepContent(
                              options: options,
                              dates: dates,
                              timeSlots: timeSlots,
                              formConfig: formConfig,
                            ),
                          ],
                        ),
                      ),
                      if (_showsFlowBottomBar)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: TimeBookingBottomBar(
                            enabled: _canContinue,
                            label: _isEditing ? '변경 완료' : '다음',
                            onNext: _handleNext,
                          ),
                        ),
                      if (_currentStep == 4 && !_isEditing)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: _paymentComplete
                              ? PaymentCompleteBottomBar(
                                  onReviewTap: _goReservationDetail,
                                  onMainTap: _goCustomerMain,
                                )
                              : PaymentBottomBar(
                                  price: _priceLabel(options),
                                  onPaymentTap: () => _handlePayment(
                                    options: options,
                                    dates: dates,
                                    timeSlots: timeSlots,
                                  ),
                                ),
                        ),
                      if (!_paymentComplete &&
                          MediaQuery.viewInsetsOf(context).bottom == 0)
                        Positioned.fill(
                          child: BookingInquiryOverlay(
                            bottom: _inquiryBottom(context),
                          ),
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

  Widget _buildStepContent({
    required List<TimeBookingOption> options,
    required List<BookingDateOption> dates,
    required List<BookingTimeSlot> timeSlots,
    required BookingInfoFormConfig formConfig,
  }) {
    if (_editSection == _EditSection.product || _currentStep == 1) {
      return TimeBookingContent(
        options: options,
        selectedIndex: _selectedOptionIndex,
        onOptionTap: (index) {
          setState(() {
            _selectedOptionIndex = _selectedOptionIndex == index ? null : index;
            _reloadSlots(options, dates);
          });
        },
      );
    }

    if (_editSection == _EditSection.schedule || _currentStep == 2) {
      return BookingScheduleContent(
        dates: dates,
        selectedDateIndex: _selectedDateIndex,
        timeSlots: timeSlots,
        selectedTimeIndex: _selectedTimeIndex,
        durationMinutes: _selectedOption(options).durationMinutes,
        onDateTap: (index) {
          if (!dates[index].available) return;
          setState(() {
            _selectedDateIndex = index;
            _reloadSlots(options, dates);
          });
        },
        onTimeTap: (index) {
          if (!timeSlots[index].available) {
            return;
          }
          setState(() {
            _selectedTimeIndex = _selectedTimeIndex == index ? null : index;
          });
        },
      );
    }

    if (_editSection == _EditSection.info || _currentStep == 3) {
      return BookingInfoInputContent(
        currentSituationEnabled: _currentSituationEnabled,
        preQuestionFields: _preQuestions.isEmpty
            ? null
            : BookingPreQuestionFields(
                questions: _preQuestions,
                answers: _preAnswers,
                showErrors: _showInfoErrors,
                onChanged: (id, value) =>
                    setState(() => _preAnswers[id] = value),
              ),
        contactMethod: _contactMethod,
        subject: _subject,
        samePhoneChecked: _samePhoneChecked,
        noticeAgreeChecked: _noticeAgreeChecked,
        privacyAgreeChecked: _privacyAgreeChecked,
        submitLabel: _editSection == _EditSection.info ? '수정 완료' : '다음',
        showExpandedAgreements: _editSection != _EditSection.info,
        availableContactMethods: formConfig.availableContactMethods,
        availableSubjects: formConfig.availableSubjects,
        customerNameController: _customerNameController,
        contactValueController: _contactValueController,
        currentSituationController: _currentSituationController,
        notifyPhoneController: _notifyPhoneController,
        topicOtherController: _topicOtherController,
        customerNameError: _showInfoErrors ? _customerNameError : null,
        contactFieldKey: _contactFieldKey,
        noticeFieldKey: _noticeFieldKey,
        contactNumberError: _showInfoErrors ? _contactValueError : null,
        currentSituationError: _showInfoErrors ? _currentSituationError : null,
        topicOtherError: _showInfoErrors ? _topicOtherError : null,
        noticeNumberError: _showInfoErrors ? _notifyPhoneError : null,
        onSubmit: _editSection == _EditSection.info ? _finishEdit : _handleNext,
        onContactMethodChanged: (method) {
          setState(() {
            _contactMethod = method;
            if (method == BookingContactMethod.kakao) {
              _samePhoneChecked = false;
            }
          });
        },
        onSubjectChanged: (subject) {
          setState(() => _subject = subject);
        },
        onSamePhoneTap: () {
          if (_contactMethod != BookingContactMethod.call) {
            return;
          }
          setState(() {
            _samePhoneChecked = !_samePhoneChecked;
            if (_samePhoneChecked) {
              _notifyPhoneController.text = _contactValueController.text;
            }
          });
        },
        onNoticeAgreeTap: () {
          setState(() {
            _noticeAgreeChecked = !_noticeAgreeChecked;
          });
        },
        onPrivacyAgreeTap: () {
          setState(() {
            _privacyAgreeChecked = !_privacyAgreeChecked;
          });
        },
      );
    }

    if (_paymentComplete) {
      return const PaymentCompleteContent();
    }

    return BookingPaymentContent(
      duration: _durationLabel(options),
      price: _priceLabel(options),
      date: _dateLabel(dates),
      time: _timeLabel(timeSlots),
      contactMethod: _contactMethod,
      customerName: _customerNameController.text,
      contactValue: _contactValueController.text,
      notifyPhone: _notifyPhoneController.text,
      onProductChange: () {
        setState(() => _editSection = _EditSection.product);
        _resetScroll();
      },
      onScheduleChange: () {
        setState(() => _editSection = _EditSection.schedule);
        _resetScroll();
      },
      onInfoChange: () {
        setState(() => _editSection = _EditSection.info);
        _resetScroll();
      },
    );
  }

  bool get _canContinue {
    if (_editSection == _EditSection.product) {
      return _selectedOptionIndex != null;
    }
    if (_editSection == _EditSection.schedule) {
      return _selectedTimeIndex != null;
    }

    return _currentStep == 1
        ? _selectedOptionIndex != null
        : _currentStep == 2
        ? _selectedTimeIndex != null
        : _noticeAgreeChecked && _privacyAgreeChecked;
  }

  void _handleNext() {
    if ((_currentStep == 3 || _editSection == _EditSection.info) &&
        !_isInfoValid) {
      _showValidationErrors();
      return;
    }
    if (!_canContinue) {
      return;
    }
    if (_editSection != _EditSection.none) {
      _finishEdit();
      return;
    }
    if (_currentStep == 1) {
      setState(() => _currentStep = 2);
      _resetScroll();
      return;
    }
    if (_currentStep == 2) {
      setState(() => _currentStep = 3);
      _resetScroll();
      return;
    }
    if (_currentStep == 3) {
      setState(() => _currentStep = 4);
      _resetScroll();
    }
  }

  void _handleBack() {
    if (_paymentComplete) {
      setState(() => _paymentComplete = false);
      _resetScroll();
      return;
    }
    if (_editSection != _EditSection.none) {
      setState(() => _editSection = _requiredSelectionEdit);
      _resetScroll();
      return;
    }
    if (_currentStep > 1) {
      setState(() => _currentStep -= 1);
      _resetScroll();
      return;
    }
    Navigator.of(context).pop();
  }

  _EditSection get _requiredSelectionEdit => _selectedOptionIndex == null
      ? _EditSection.product
      : _selectedTimeIndex == null
      ? _EditSection.schedule
      : _EditSection.none;

  void _finishEdit() {
    if (!_isInfoValid) {
      _showValidationErrors();
      return;
    }
    setState(() {
      _editSection = _requiredSelectionEdit;
      _currentStep = 4;
      _paymentComplete = false;
      _showInfoErrors = false;
    });
    _resetScroll();
  }

  void _goCustomerMain() {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.customer, (route) => false);
  }

  void _goReservationDetail() {
    Navigator.of(context).pushNamed(AppRoutes.customerReservationDetail);
  }

  Future<void> _handlePayment({
    required List<TimeBookingOption> options,
    required List<BookingDateOption> dates,
    required List<BookingTimeSlot> timeSlots,
  }) async {
    if (_isPaying || _isPaymentNoticeOpen) {
      return;
    }
    if (!_isInfoValid) {
      _showValidationErrors();
      return;
    }
    final optionIndex = _selectedOptionIndex;
    final timeIndex = _selectedTimeIndex;
    final option = optionIndex == null
        ? null
        : options.elementAtOrNull(optionIndex);
    final date = dates.elementAtOrNull(_selectedDateIndex);
    final slot = timeIndex == null
        ? null
        : timeSlots.elementAtOrNull(timeIndex);
    if (option == null ||
        date == null ||
        !date.available ||
        slot == null ||
        !slot.available) {
      setState(() {
        _selectedTimeIndex = null;
        _editSection = option == null
            ? _EditSection.product
            : _EditSection.schedule;
      });
      _resetScroll();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('상담 날짜와 시간을 다시 선택해주세요.')));
      return;
    }
    _isPaymentNoticeOpen = true;
    bool confirmed;
    try {
      confirmed = await showPaymentNoticeSheet(context);
    } finally {
      _isPaymentNoticeOpen = false;
    }
    if (!mounted || !confirmed) {
      return;
    }
    setState(() => _isPaying = true);
    try {
      final reservation = await _api.createReservation(
        option: option,
        date: date,
        slot: slot,
        contactMethod: _contactMethod,
        subject: _subject,
        customerName: _customerNameController.text,
        contactValue: _contactValueController.text,
        notifyPhone: _notifyPhoneController.text,
        currentSituation: _currentSituationController.text,
        topicOther: _topicOtherController.text,
        preQuestionAnswers: preQuestionPayload(_preQuestions, _preAnswers),
        agreedTerms: _noticeAgreeChecked,
        agreedPrivacy: _privacyAgreeChecked,
      );
      final paymentApi = PaymentApi();
      if (!mounted) return;
      final completed = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => PaymentFlowScreen(
            onPay: () =>
                paymentApi.captureMock(reservation['reservationId'] as int),
            hasRegisteredAccount: false,
            reservation: {
              'type': 'time',
              'sellerName': _api.sellerName,
              'price': '${reservation['estimatedAmount']}원',
              'date': _dateLabel(dates),
              'customerName': _customerNameController.text.trim(),
              'contactValue': _contactValueController.text.trim(),
              'notifyPhone': _notifyPhoneController.text.trim(),
              'currentSituation': _currentSituationController.text.trim(),
              'topicOther': _topicOtherController.text.trim(),
              'subject': _subject,
              'agreedTerms': _noticeAgreeChecked,
              'agreedPrivacy': _privacyAgreeChecked,
              'product': _selectedOption(options),
              'time': _timeLabel(timeSlots),
            },
          ),
        ),
      );
      if (mounted && completed == true) {
        setState(() => _paymentComplete = true);
        _resetScroll();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  void _resetScroll() {
    FocusManager.instance.primaryFocus?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) _scrollController.jumpTo(0);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    for (final controller in _infoControllers) {
      controller.removeListener(_handleInfoInputChanged);
    }
    _customerNameController.dispose();
    _contactValueController.dispose();
    _currentSituationController.dispose();
    _notifyPhoneController.dispose();
    _topicOtherController.dispose();
    super.dispose();
  }

  List<TextEditingController> get _infoControllers => [
    _customerNameController,
    _contactValueController,
    _currentSituationController,
    _notifyPhoneController,
    _topicOtherController,
  ];

  void _handleInfoInputChanged() {
    if (_showInfoErrors && mounted) {
      setState(() {});
    }
  }

  void _showValidationErrors() {
    setState(() {
      _showInfoErrors = true;
      _currentStep = 3;
      _editSection = _EditSection.none;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = _contactValueError != null
          ? _contactFieldKey.currentContext
          : _notifyPhoneError != null
          ? _noticeFieldKey.currentContext
          : null;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          alignment: 0.1,
          duration: const Duration(milliseconds: 250),
        );
      }
    });
  }

  bool get _isInfoValid {
    return preQuestionsValid(_preQuestions, _preAnswers) &&
        _customerNameError == null &&
        _contactValueError == null &&
        _currentSituationError == null &&
        _topicOtherError == null &&
        _notifyPhoneError == null &&
        _noticeAgreeChecked &&
        _privacyAgreeChecked;
  }

  String? get _customerNameError {
    return _customerNameController.text.trim().isEmpty ? '이름을 입력해주세요.' : null;
  }

  String? get _contactValueError {
    final value = _contactValueController.text.trim();
    if (_contactMethod == BookingContactMethod.kakao) {
      return value.isEmpty ? '카카오톡 ID 또는 오픈채팅 링크를 입력해주세요.' : null;
    }
    return _isPhoneNumber(value) ? null : '전화번호 형식에 맞게 입력해주세요.';
  }

  String? get _currentSituationError {
    return _currentSituationEnabled &&
            _currentSituationController.text.trim().isEmpty
        ? '현재 상황을 입력해주세요.'
        : null;
  }

  String? get _topicOtherError {
    return _subjectEnabled &&
            _subject.isOther &&
            _topicOtherController.text.trim().isEmpty
        ? '상담 주제를 입력해주세요.'
        : null;
  }

  String? get _notifyPhoneError {
    return _isPhoneNumber(_notifyPhoneController.text.trim())
        ? null
        : '전화번호 형식에 맞게 작성해주세요.';
  }

  bool _isPhoneNumber(String value) {
    return RegExp(r'^010-\d{4}-\d{4}$').hasMatch(value) &&
        value != '010-0000-0000';
  }

  bool get _isEditing => _editSection != _EditSection.none;

  bool get _showsFlowBottomBar {
    return _editSection == _EditSection.product ||
        _editSection == _EditSection.schedule ||
        (!_isEditing && _currentStep < 3);
  }

  int get _visibleStep {
    return switch (_editSection) {
      _EditSection.product => 1,
      _EditSection.schedule => 2,
      _EditSection.info => 3,
      _EditSection.none => _currentStep,
    };
  }

  String get _headerTitle {
    return switch (_visibleStep) {
      1 => '상담 유형 선택',
      2 => '상담 일정 선택',
      3 => '예약 정보 입력',
      _ => '결제',
    };
  }

  String _durationLabel(List<TimeBookingOption> options) {
    final selectedOption = _selectedOption(options);
    return selectedOption.title.replaceAll(' 상담', '');
  }

  String _priceLabel(List<TimeBookingOption> options) {
    return _selectedOption(options).price;
  }

  TimeBookingOption _selectedOption(List<TimeBookingOption> options) {
    if (options.isEmpty) {
      return const TimeBookingOption(
        title: '30분 상담',
        price: '30,000원',
        description: '',
      );
    }
    final index = _selectedOptionIndex ?? 1;
    return options[index.clamp(0, options.length - 1)];
  }

  String _dateLabel(List<BookingDateOption> dates) {
    if (dates.isEmpty) {
      return '날짜를 선택해주세요';
    }
    final date = dates[_selectedDateIndex.clamp(0, dates.length - 1)];
    final value = date.date;
    return value == null
        ? date.day
        : '${value.month}월 ${value.day}일 ${['월', '화', '수', '목', '금', '토', '일'][value.weekday - 1]}요일';
  }

  String _timeLabel(List<BookingTimeSlot> timeSlots) {
    final index = _selectedTimeIndex;
    final slot = index == null ? null : timeSlots.elementAtOrNull(index);
    if (slot == null) return '시간을 선택해주세요';
    if (slot.startsAt != null && slot.endsAt != null) return slot.displayRange;
    final parts = slot.label.split(':');
    if (parts.length != 2) {
      return slot.label;
    }
    return '${parts[0]}시 ${parts[1]}분';
  }
}
