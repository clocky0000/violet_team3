import '../booking_pre_questions.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/router.dart';
import '../payment/payment_flow_screen.dart';
import '../payment/payment_api.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/payment_notice_sheet.dart';
import '../../../core/widgets/booking_inquiry_overlay.dart';
import '../time_booking/time_booking_components.dart'
    show PaymentCompleteBottomBar, PaymentCompleteContent;
import 'question_booking_api.dart';
import 'question_booking_components.dart';

enum _QuestionEditSection { none, product, schedule, info }

class QuestionBookingScreen extends StatefulWidget {
  const QuestionBookingScreen({super.key});

  static const scrollViewKey = Key('question-booking-scroll-view');

  @override
  State<QuestionBookingScreen> createState() => _QuestionBookingScreenState();
}

class _QuestionBookingScreenState extends State<QuestionBookingScreen> {
  final QuestionBookingApi _api = QuestionBookingApi();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _contactValueController = TextEditingController();
  final TextEditingController _currentSituationController =
      TextEditingController();
  final TextEditingController _notifyPhoneController = TextEditingController();
  final TextEditingController _topicOtherController = TextEditingController();
  final List<TextEditingController> _questionControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );

  late final Future<QuestionBookingConfig> _config = _api.fetchConfig();
  late final Future<List<QuestionBookingDateOption>> _dates = _api
      .fetchDateOptions();

  final Map<int, String> _preAnswers = {};
  List<BookingPreQuestion> _preQuestions = const [];
  bool _currentSituationEnabled = true;
  bool _subjectEnabled = true;
  var _currentStep = 1;
  var _editSection = _QuestionEditSection.none;
  var _paymentComplete = false;
  var _questionCount = 1;
  var _selectedDateIndex = -1;
  var _subject = QuestionBookingSubject.etc;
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
        future: Future.wait([_config, _dates]),
        builder: (context, snapshot) {
          final config =
              snapshot.data?.elementAtOrNull(0) as QuestionBookingConfig? ??
              const QuestionBookingConfig(
                pricePerQuestion: 7000,
                maxQuestionCount: 5,
              );
          if (config.topics.isNotEmpty && !config.topics.contains(_subject)) {
            _subject = config.topics.first;
          }
          final dates =
              snapshot.data?.elementAtOrNull(1)
                  as List<QuestionBookingDateOption>? ??
              const <QuestionBookingDateOption>[];

          _preQuestions = config.preQuestions;
          _currentSituationEnabled = config.currentSituationEnabled;
          _subjectEnabled = config.topics.isNotEmpty;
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
                        key: QuestionBookingScreen.scrollViewKey,
                        controller: _scrollController,
                        child: Column(
                          children: [
                            QuestionBookingHeader(
                              title: _headerTitle,
                              currentStep: _visibleStep,
                              onBack: _handleBack,
                            ),
                            _buildStepContent(config: config, dates: dates),
                          ],
                        ),
                      ),
                      if (_showsFlowBottomBar)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: QuestionBookingBottomBar(
                            label: _isEditing ? '변경 완료' : '다음',
                            enabled:
                                _visibleStep != 2 || _hasAvailableDate(dates),
                            onNext: () {
                              if (dates.isNotEmpty &&
                                  (_visibleStep != 2 ||
                                      _hasAvailableDate(dates))) {
                                _handleNext();
                              }
                            },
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
                              : QuestionPaymentBottomBar(
                                  price: _priceLabel(config),
                                  onPaymentTap: () => _handlePayment(
                                    config: config,
                                    dates: dates,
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

  void _decreaseCount() {
    if (_questionCount <= 1) {
      return;
    }
    setState(() => _questionCount -= 1);
  }

  void _increaseCount(int maxQuestionCount) {
    if (_questionCount >= maxQuestionCount) {
      return;
    }
    setState(() => _questionCount += 1);
  }

  Widget _buildStepContent({
    required QuestionBookingConfig config,
    required List<QuestionBookingDateOption> dates,
  }) {
    if (_editSection == _QuestionEditSection.product || _currentStep == 1) {
      return QuestionCountContent(
        count: _questionCount,
        pricePerQuestion: config.pricePerQuestion,
        maxQuestionCount: config.maxQuestionCount,
        onDecrease: _decreaseCount,
        onIncrease: () => _increaseCount(config.maxQuestionCount),
      );
    }

    if (_editSection == _QuestionEditSection.schedule || _currentStep == 2) {
      return QuestionScheduleContent(
        dates: dates,
        selectedDateIndex: _selectedDateIndex,
        onDateTap: (index) {
          if (dates[index].available) {
            setState(() => _selectedDateIndex = index);
          }
        },
      );
    }

    if (_editSection == _QuestionEditSection.info || _currentStep == 3) {
      return QuestionInfoInputContent(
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
        questionCount: _questionCount,
        subject: _subject,
        availableSubjects: config.topics,
        noticeAgreeChecked: _noticeAgreeChecked,
        privacyAgreeChecked: _privacyAgreeChecked,
        submitLabel: _editSection == _QuestionEditSection.info ? '수정 완료' : '다음',
        onSubjectChanged: (subject) {
          setState(() => _subject = subject);
        },
        onNoticeAgreeTap: () {
          setState(() => _noticeAgreeChecked = !_noticeAgreeChecked);
        },
        onPrivacyAgreeTap: () {
          setState(() => _privacyAgreeChecked = !_privacyAgreeChecked);
        },
        onSubmit: _editSection == _QuestionEditSection.info
            ? _finishEdit
            : _handleNext,
        customerNameController: _customerNameController,
        contactValueController: _contactValueController,
        currentSituationController: _currentSituationController,
        notifyPhoneController: _notifyPhoneController,
        topicOtherController: _topicOtherController,
        questionControllers: _questionControllers,
        customerNameError: _showInfoErrors ? _customerNameError : null,
        contactValueError: _showInfoErrors ? _contactValueError : null,
        currentSituationError: _showInfoErrors ? _currentSituationError : null,
        topicOtherError: _showInfoErrors ? _topicOtherError : null,
        questionErrors: _showInfoErrors ? _questionErrors : const [],
        notifyPhoneError: _showInfoErrors ? _notifyPhoneError : null,
      );
    }

    if (_paymentComplete) {
      return const PaymentCompleteContent();
    }

    return QuestionPaymentContent(
      questionCount: _questionCount,
      price: _priceLabel(config),
      date: _dateLabel(dates),
      customerName: _customerNameController.text,
      contactValue: _contactValueController.text,
      notifyPhone: _notifyPhoneController.text,
      onProductChange: () {
        setState(() => _editSection = _QuestionEditSection.product);
        _resetScroll();
      },
      onScheduleChange: () {
        setState(() => _editSection = _QuestionEditSection.schedule);
        _resetScroll();
      },
      onInfoChange: () {
        setState(() => _editSection = _QuestionEditSection.info);
        _resetScroll();
      },
    );
  }

  void _handleBack() {
    if (_paymentComplete) {
      setState(() => _paymentComplete = false);
      _resetScroll();
      return;
    }
    if (_editSection != _QuestionEditSection.none) {
      setState(() => _editSection = _QuestionEditSection.none);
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

  void _handleNext() {
    if ((_currentStep == 3 || _editSection == _QuestionEditSection.info) &&
        !_isInfoValid) {
      setState(() => _showInfoErrors = true);
      return;
    }
    if (_editSection != _QuestionEditSection.none) {
      _finishEdit();
      return;
    }
    if (_currentStep < 4) {
      setState(() => _currentStep += 1);
      _resetScroll();
    }
  }

  void _finishEdit() {
    if (!_isInfoValid) {
      setState(() => _showInfoErrors = true);
      return;
    }
    setState(() {
      _editSection = _QuestionEditSection.none;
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
    required QuestionBookingConfig config,
    required List<QuestionBookingDateOption> dates,
  }) async {
    if (_isPaying || _isPaymentNoticeOpen || !_hasAvailableDate(dates)) {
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
        config: config,
        questionCount: _questionCount,
        date: dates[_selectedDateIndex],
        topicCode: config.topics.isEmpty ? '' : _subject.code,
        questions: _questionControllers
            .take(_questionCount)
            .map((c) => c.text)
            .toList(),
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
            hasRegisteredAccount: true,
            reservation: {
              'type': 'question',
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
              'product': config,
              'questionCount': _questionCount,
              'questions': _questionControllers
                  .take(_questionCount)
                  .map((c) => c.text)
                  .toList(),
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

  bool _hasAvailableDate(List<QuestionBookingDateOption> dates) =>
      _selectedDateIndex >= 0 &&
      _selectedDateIndex < dates.length &&
      dates[_selectedDateIndex].available;

  void _resetScroll() {
    FocusManager.instance.primaryFocus?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  @override
  void dispose() {
    for (final controller in _infoControllers) {
      controller.removeListener(_handleInfoInputChanged);
    }
    _scrollController.dispose();
    _customerNameController.dispose();
    _contactValueController.dispose();
    _currentSituationController.dispose();
    _notifyPhoneController.dispose();
    _topicOtherController.dispose();
    for (final controller in _questionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> get _infoControllers => [
    _customerNameController,
    _contactValueController,
    _currentSituationController,
    _notifyPhoneController,
    _topicOtherController,
    ..._questionControllers,
  ];

  void _handleInfoInputChanged() {
    if (_showInfoErrors && mounted) {
      setState(() {});
    }
  }

  bool get _isInfoValid {
    return preQuestionsValid(_preQuestions, _preAnswers) &&
        _customerNameError == null &&
        _contactValueError == null &&
        _currentSituationError == null &&
        _topicOtherError == null &&
        _questionErrors.every((error) => error == null) &&
        _notifyPhoneError == null &&
        _noticeAgreeChecked &&
        _privacyAgreeChecked;
  }

  String? get _customerNameError {
    return _customerNameController.text.trim().isEmpty ? '이름을 입력해주세요.' : null;
  }

  String? get _contactValueError {
    return _contactValueController.text.trim().isEmpty
        ? '카카오톡 ID 또는 오픈채팅 링크를 입력해주세요.'
        : null;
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

  List<String?> get _questionErrors {
    return [
      for (var index = 0; index < _questionCount; index++)
        _questionControllers[index].text.trim().isEmpty
            ? '질문 내용을 입력해주세요.'
            : null,
    ];
  }

  String? get _notifyPhoneError {
    return _isPhoneNumber(_notifyPhoneController.text.trim())
        ? null
        : '전화번호 형식에 맞게 작성해주세요.';
  }

  bool _isPhoneNumber(String value) {
    final normalized = value.replaceAll('-', '');
    return RegExp(r'^010\d{8}$').hasMatch(normalized) &&
        !RegExp(r'^0100+$').hasMatch(normalized);
  }

  bool get _isEditing => _editSection != _QuestionEditSection.none;

  bool get _showsFlowBottomBar {
    return _editSection == _QuestionEditSection.product ||
        _editSection == _QuestionEditSection.schedule ||
        (!_isEditing && _currentStep < 3);
  }

  int get _visibleStep {
    return switch (_editSection) {
      _QuestionEditSection.product => 1,
      _QuestionEditSection.schedule => 2,
      _QuestionEditSection.info => 3,
      _QuestionEditSection.none => _currentStep,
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

  String _priceLabel(QuestionBookingConfig config) {
    return _formatPrice(_questionCount * config.pricePerQuestion);
  }

  String _dateLabel(List<QuestionBookingDateOption> dates) {
    if (dates.isEmpty) {
      return '예약 가능한 날짜가 없습니다';
    }
    if (!_hasAvailableDate(dates)) return '날짜를 선택해주세요';
    final selected = dates[_selectedDateIndex];
    final value = selected.date;
    return value == null
        ? selected.day
        : '${value.month}월 ${value.day}일 ${['월', '화', '수', '목', '금', '토', '일'][value.weekday - 1]}요일';
  }
}

String _formatPrice(int value) {
  final source = value.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < source.length; index++) {
    final remaining = source.length - index;
    buffer.write(source[index]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write(',');
    }
  }
  return '$buffer원';
}
