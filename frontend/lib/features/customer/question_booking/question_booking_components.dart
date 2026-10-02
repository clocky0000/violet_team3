import '../../../core/formatters/phone_number_formatter.dart';
import '../booking_topic.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/booking_progress_bar.dart';
import '../../../core/widgets/booking_info_card.dart';
import '../../../core/widgets/caution_panel.dart';
import '../../../core/widgets/contact_method_button.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/quantity_button.dart';
import '../../../core/widgets/sub_button.dart';
import 'question_booking_api.dart';

class QuestionBookingHeader extends StatelessWidget {
  const QuestionBookingHeader({
    super.key,
    required this.title,
    required this.currentStep,
    required this.onBack,
  });

  final String title;
  final int currentStep;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        NavBarTop(title: title, onBack: onBack),
        BookingProgressBar(currentStep: currentStep, totalSteps: 4),
      ],
    );
  }
}

class QuestionCountContent extends StatelessWidget {
  const QuestionCountContent({
    super.key,
    required this.count,
    required this.pricePerQuestion,
    required this.maxQuestionCount,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int count;
  final int pricePerQuestion;
  final int maxQuestionCount;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '질문제 상담',
                  style: AppTextStyles.title18SemiBold.copyWith(
                    color: AppColors.gray900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'YES or NO처럼 간단히 확인하고 싶은 질문에 추천드립니다.\n'
                  '실시간 상담이 아닌 간단 답변 리딩으로 진행됩니다.\n'
                  '자세한 상담을 원하시는 경우\n'
                  '시간제 상담으로 예약 부탁드립니다.',
                  style: AppTextStyles.body12Regular.copyWith(
                    color: AppColors.gray700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const _Division(),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '질문 개수 선택',
                  style: AppTextStyles.title16SemiBold.copyWith(
                    color: AppColors.gray900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '질문이 5개 이상일 경우, 시간제 상담을 추천드립니다.',
                  style: AppTextStyles.body12Regular.copyWith(
                    color: AppColors.gray600,
                  ),
                ),
                const SizedBox(height: 10),
                _QuestionCounterCard(
                  count: count,
                  pricePerQuestion: pricePerQuestion,
                  maxQuestionCount: maxQuestionCount,
                  onDecrease: onDecrease,
                  onIncrease: onIncrease,
                ),
                const SizedBox(height: 10),
                _QuestionTotalCard(totalPrice: count * pricePerQuestion),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QuestionBookingBottomBar extends StatelessWidget {
  const QuestionBookingBottomBar({
    super.key,
    this.label = '다음',
    this.enabled = true,
    required this.onNext,
  });

  final String label;
  final bool enabled;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.baseWhite,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: AppButton(
          label: label,
          width: double.infinity,
          onPressed: enabled ? onNext : null,
        ),
      ),
    );
  }
}

class QuestionInfoInputContent extends StatelessWidget {
  const QuestionInfoInputContent({
    super.key,
    required this.questionCount,
    required this.subject,
    required this.noticeAgreeChecked,
    required this.privacyAgreeChecked,
    required this.onSubjectChanged,
    required this.onNoticeAgreeTap,
    required this.onPrivacyAgreeTap,
    required this.onSubmit,
    required this.customerNameController,
    required this.contactValueController,
    required this.currentSituationController,
    required this.notifyPhoneController,
    required this.topicOtherController,
    required this.questionControllers,
    this.customerNameError,
    this.contactValueError,
    this.currentSituationError,
    this.topicOtherError,
    this.questionErrors = const [],
    this.notifyPhoneError,
    this.preQuestionFields,
    this.currentSituationEnabled = true,
    this.submitLabel = '다음',
    this.availableSubjects = const [],
  });

  final int questionCount;
  final List<BookingTopic> availableSubjects;
  final QuestionBookingSubject subject;
  final bool noticeAgreeChecked;
  final bool privacyAgreeChecked;
  final ValueChanged<QuestionBookingSubject> onSubjectChanged;
  final VoidCallback onNoticeAgreeTap;
  final VoidCallback onPrivacyAgreeTap;
  final VoidCallback onSubmit;
  final TextEditingController customerNameController;
  final TextEditingController contactValueController;
  final TextEditingController currentSituationController;
  final TextEditingController notifyPhoneController;
  final TextEditingController topicOtherController;
  final List<TextEditingController> questionControllers;
  final String? customerNameError;
  final String? contactValueError;
  final String? currentSituationError;
  final String? topicOtherError;
  final List<String?> questionErrors;
  final String? notifyPhoneError;
  final Widget? preQuestionFields;
  final bool currentSituationEnabled;
  final String submitLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
            child: _QuestionSection(
              title: '예약자 정보',
              subtitle: '답변 전달과 예약 확인에 필요한 정보를 입력해주세요.',
              children: [
                _LabeledBox(
                  label: '상담에서 사용할 이름을 알려주세요.',
                  placeholder: '닉네임 또는 이름',
                  controller: customerNameController,
                  errorText: customerNameError,
                ),
                _KakaoAnswerInput(
                  controller: contactValueController,
                  errorText: contactValueError,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const _Division(),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _QuestionSection(
              title: '사전 질문',
              subtitle: '원활한 상담을 위해 상담사가 요청한 내용을 작성해주세요.',
              children: [
                if (availableSubjects.isNotEmpty)
                  _QuestionSubjectInput(
                    subjects: availableSubjects,
                    subject: subject,
                    topicOtherController: topicOtherController,
                    onChanged: onSubjectChanged,
                    topicOtherError: topicOtherError,
                  ),
                if (currentSituationEnabled)
                  _LabeledBox(
                    label: '현재 상황을 자세히 알려주세요.',
                    placeholder: '현재 상황과 고민을 구체적으로 작성해주세요.',
                    controller: currentSituationController,
                    height: 102,
                    errorText: currentSituationError,
                  ),
                ?preQuestionFields,
              ],
            ),
          ),
          const SizedBox(height: 28),
          const _Division(),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _QuestionSection(
              title: '질문 작성',
              subtitle: '짧고 명확하게 확인하고 싶은 질문을 작성해주세요.',
              children: [
                for (var index = 0; index < questionCount; index++)
                  _LabeledBox(
                    label: _questionLabel(index),
                    placeholder: _questionPlaceholder(index),
                    controller: questionControllers[index],
                    height: 102,
                    errorText: index < questionErrors.length
                        ? questionErrors[index]
                        : null,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const _Division(),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _QuestionSection(
              title: '예약 안내 연락처',
              subtitle:
                  '예약 안내와 다음 결제 시 이전 결제 정보 확인에 사용돼요.\n정확한 휴대폰 번호를 입력해주세요.',
              children: [
                _LabeledBox(
                  label: '휴대폰 번호',
                  placeholder: '010-0000-0000',
                  controller: notifyPhoneController,
                  filled: true,
                  keyboardType: TextInputType.phone,
                  errorText: notifyPhoneError,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const _Division(),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _QuestionAgreementSection(
              noticeAgreeChecked: noticeAgreeChecked,
              privacyAgreeChecked: privacyAgreeChecked,
              onNoticeAgreeTap: onNoticeAgreeTap,
              onPrivacyAgreeTap: onPrivacyAgreeTap,
            ),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AppButton(
              label: submitLabel,
              width: double.infinity,
              state: noticeAgreeChecked && privacyAgreeChecked
                  ? AppButtonState.normal
                  : AppButtonState.disabled,
              onPressed: noticeAgreeChecked && privacyAgreeChecked
                  ? onSubmit
                  : null,
            ),
          ),
          const _HomeIndicator(),
        ],
      ),
    );
  }

  String _questionLabel(int index) {
    const labels = ['첫 번째 질문', '두 번째 질문', '세 번째 질문', '네 번째 질문', '다섯 번째 질문'];
    if (index < labels.length) {
      return labels[index];
    }
    return '${index + 1}번째 질문';
  }

  String _questionPlaceholder(int index) {
    const placeholders = ['예) 이번 주 안에 연락이 올까요?', '예) 재회 가능성이 있을까요?'];
    if (index < placeholders.length) {
      return placeholders[index];
    }
    return '확인하고 싶은 질문을 작성해주세요.';
  }
}

typedef QuestionBookingSubject = BookingTopic;

class QuestionPaymentContent extends StatelessWidget {
  const QuestionPaymentContent({
    super.key,
    required this.questionCount,
    required this.price,
    required this.date,
    required this.customerName,
    required this.contactValue,
    required this.notifyPhone,
    required this.onProductChange,
    required this.onScheduleChange,
    required this.onInfoChange,
  });

  final int questionCount;
  final String price;
  final String date;
  final String customerName;
  final String contactValue;
  final String notifyPhone;
  final VoidCallback onProductChange;
  final VoidCallback onScheduleChange;
  final VoidCallback onInfoChange;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        children:
            [
                  _PaymentSection(
                    title: '상담 상품 정보',
                    actionLabel: '변경',
                    onActionTap: onProductChange,
                    child: BookingInfoCard.price(
                      width: double.infinity,
                      rows: [
                        const BookingInfoRow(title: '상담 종류', value: '질문제'),
                        BookingInfoRow(
                          title: '질문 개수',
                          value: '$questionCount개',
                        ),
                      ],
                      totalLabel: '결제 금액',
                      totalValue: price,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const _Division(),
                  const SizedBox(height: 28),
                  _PaymentSection(
                    title: '예약 일정',
                    actionLabel: '변경',
                    onActionTap: onScheduleChange,
                    child: BookingInfoCard(
                      width: double.infinity,
                      textSize: BookingInfoCardTextSize.title14,
                      rows: [BookingInfoRow(title: '날짜', value: date)],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const _Division(),
                  const SizedBox(height: 28),
                  _PaymentSection(
                    title: '예약자 정보',
                    actionLabel: '수정',
                    onActionTap: onInfoChange,
                    child: BookingInfoCard(
                      width: double.infinity,
                      textSize: BookingInfoCardTextSize.title14,
                      rows: [
                        BookingInfoRow(
                          title: '예약자명',
                          value: _display(customerName),
                        ),
                        BookingInfoRow(
                          title: '답변 받을 카카오톡',
                          value: _display(contactValue),
                        ),
                        BookingInfoRow(
                          title: '예약 안내 연락처',
                          value: _display(notifyPhone),
                        ),
                      ],
                    ),
                  ),
                ]
                .map(
                  (child) => child is _Division
                      ? child
                      : Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: child,
                        ),
                )
                .toList(),
      ),
    );
  }

  String _display(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? '-' : trimmed;
  }
}

class QuestionPaymentBottomBar extends StatelessWidget {
  const QuestionPaymentBottomBar({
    super.key,
    required this.price,
    required this.onPaymentTap,
  });

  final String price;
  final VoidCallback onPaymentTap;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.baseWhite,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 16, color: AppColors.primary500),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    '결제 후 상담사 승인 시 예약이 최종 확정됩니다.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body12Medium.copyWith(
                      color: AppColors.primary500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppButton(
              label: '${price.replaceAll(',', '')} 결제하기',
              width: double.infinity,
              onPressed: onPaymentTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentSection extends StatelessWidget {
  const _PaymentSection({
    required this.title,
    required this.actionLabel,
    required this.onActionTap,
    required this.child,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onActionTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.title16SemiBold.copyWith(
                  color: AppColors.gray900,
                ),
              ),
            ),
            SubButton(label: actionLabel, onTap: onActionTap),
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class QuestionScheduleContent extends StatelessWidget {
  const QuestionScheduleContent({
    super.key,
    required this.dates,
    required this.selectedDateIndex,
    required this.onDateTap,
  });

  final List<QuestionBookingDateOption> dates;
  final int selectedDateIndex;
  final ValueChanged<int> onDateTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
            child: Column(
              children: [
                _QuestionDateSelector(
                  dates: dates,
                  selectedIndex: selectedDateIndex,
                  onDateTap: onDateTap,
                ),
                const SizedBox(height: 24),
                const CautionPanel(
                  title: '질문제 상담 안내',
                  body:
                      '질문제 상담은 별도의 상담 시간을 선택하지 않습니다.\n상담은 예약 순서대로 진행되며 상담사가 승인 후,\n최대 3시간 이내 카톡으로 답변드립니다.',
                  tone: CautionPanelTone.primary,
                  width: double.infinity,
                  bodyMaxLines: 3,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const _Division(),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '선택한 일정',
                  style: AppTextStyles.title16SemiBold.copyWith(
                    color: AppColors.gray900,
                  ),
                ),
                const SizedBox(height: 10),
                BookingInfoCard(
                  width: double.infinity,
                  rows: [BookingInfoRow(title: '날짜', value: _dateLabel)],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String get _dateLabel {
    if (!dates.any((date) => date.available)) {
      return '예약 가능한 날짜가 없습니다';
    }
    if (selectedDateIndex < 0 || !dates[selectedDateIndex].available) {
      return '날짜를 선택해주세요';
    }
    final selected = dates[selectedDateIndex.clamp(0, dates.length - 1)];
    final value = selected.date;
    return value == null
        ? selected.day
        : '${value.month}월 ${value.day}일 ${['월', '화', '수', '목', '금', '토', '일'][value.weekday - 1]}요일';
  }
}

class _QuestionSection extends StatelessWidget {
  const _QuestionSection({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.title18SemiBold.copyWith(
            color: AppColors.gray900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: AppTextStyles.body12Regular.copyWith(color: AppColors.gray600),
        ),
        const SizedBox(height: 20),
        const Divider(height: 1, thickness: 1, color: AppColors.gray50),
        const SizedBox(height: 20),
        for (var index = 0; index < children.length; index++) ...[
          children[index],
          if (index != children.length - 1) const SizedBox(height: 20),
        ],
      ],
    );
  }
}

class _LabeledBox extends StatelessWidget {
  const _LabeledBox({
    required this.label,
    required this.placeholder,
    required this.controller,
    this.height = 51,
    this.filled = false,
    this.keyboardType,
    this.errorText,
  });

  final String label;
  final String placeholder;
  final TextEditingController controller;
  final double height;
  final bool filled;
  final TextInputType? keyboardType;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.title14SemiBold.copyWith(
            color: AppColors.gray800,
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: Colors.transparent,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: keyboardType == TextInputType.phone
                  ? [const PhoneNumberFormatter()]
                  : null,
              maxLines: height > 60 ? 3 : 1,
              textAlignVertical: height > 60
                  ? TextAlignVertical.top
                  : TextAlignVertical.center,
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle: AppTextStyles.body12Regular.copyWith(
                  color: AppColors.gray300,
                ),
                filled: true,
                fillColor: AppColors.baseWhite,
                contentPadding: const EdgeInsets.all(16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: errorText == null
                        ? AppColors.gray200
                        : AppColors.red500,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: errorText == null
                        ? AppColors.primary500
                        : AppColors.red500,
                  ),
                ),
              ),
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.gray800,
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          _QuestionErrorMessage(text: errorText!),
        ],
      ],
    );
  }
}

class _KakaoAnswerInput extends StatelessWidget {
  const _KakaoAnswerInput({required this.controller, this.errorText});

  final TextEditingController controller;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PlainBox(
          label: '답변 받을 카카오톡 정보를 작성해주세요.',
          placeholder: '카카오톡 ID 또는 오픈채팅 링크',
          controller: controller,
          errorText: errorText,
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(Icons.info_outline, size: 16, color: AppColors.gray500),
            const SizedBox(width: 4),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  maxLines: 1,
                  softWrap: false,
                  '카카오톡 ID로 연락드려요. 아이디 검색이 가능하도록 설정해주세요.',
                  style: AppTextStyles.body12Regular.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PlainBox extends StatelessWidget {
  const _PlainBox({
    required this.label,
    required this.placeholder,
    required this.controller,
    this.errorText,
  });

  final String label;
  final String placeholder;
  final TextEditingController controller;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return _LabeledBox(
      label: label,
      placeholder: placeholder,
      controller: controller,
      filled: true,
      errorText: errorText,
    );
  }
}

class _QuestionSubjectInput extends StatelessWidget {
  const _QuestionSubjectInput({
    required this.subjects,
    required this.subject,
    required this.topicOtherController,
    required this.onChanged,
    this.topicOtherError,
  });

  final List<BookingTopic> subjects;
  final QuestionBookingSubject subject;
  final TextEditingController topicOtherController;
  final ValueChanged<QuestionBookingSubject> onChanged;
  final String? topicOtherError;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '어떤 주제로 상담받고 싶나요?',
          style: AppTextStyles.title14SemiBold.copyWith(
            color: AppColors.gray800,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var index = 0; index < subjects.length; index++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == subjects.length - 1 ? 0 : 8,
                  ),
                  child: ContactMethodButton(
                    label: subjects[index].label,
                    size: ContactMethodButtonSize.small,
                    width: double.infinity,
                    state: subject == subjects[index]
                        ? ContactMethodButtonState.selected
                        : ContactMethodButtonState.normal,
                    onTap: () => onChanged(subjects[index]),
                  ),
                ),
              ),
          ],
        ),
        if (subject.isOther) ...[
          const SizedBox(height: 8),
          _SimpleInputBox(
            text: '상담 주제를 직접 입력해주세요.',
            controller: topicOtherController,
            errorText: topicOtherError,
          ),
        ],
      ],
    );
  }
}

class _SimpleInputBox extends StatelessWidget {
  const _SimpleInputBox({
    required this.text,
    required this.controller,
    this.errorText,
  });

  final String text;
  final TextEditingController controller;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Colors.transparent,
          child: SizedBox(
            height: 51,
            width: double.infinity,
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: text,
                hintStyle: AppTextStyles.body12Regular.copyWith(
                  color: AppColors.gray300,
                ),
                filled: true,
                fillColor: AppColors.baseWhite,
                contentPadding: const EdgeInsets.all(16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: errorText == null
                        ? AppColors.gray200
                        : AppColors.red500,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: errorText == null
                        ? AppColors.primary500
                        : AppColors.red500,
                  ),
                ),
              ),
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.gray800,
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          _QuestionErrorMessage(text: errorText!),
        ],
      ],
    );
  }
}

class _QuestionErrorMessage extends StatelessWidget {
  const _QuestionErrorMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.body12Regular.copyWith(color: AppColors.red500),
    );
  }
}

class _QuestionAgreementSection extends StatelessWidget {
  const _QuestionAgreementSection({
    required this.noticeAgreeChecked,
    required this.privacyAgreeChecked,
    required this.onNoticeAgreeTap,
    required this.onPrivacyAgreeTap,
  });

  final bool noticeAgreeChecked;
  final bool privacyAgreeChecked;
  final VoidCallback onNoticeAgreeTap;
  final VoidCallback onPrivacyAgreeTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.error, size: 20, color: AppColors.primary500),
            const SizedBox(width: 4),
            Text(
              '예약 전 확인해주세요.',
              style: AppTextStyles.title18SemiBold.copyWith(
                color: AppColors.gray900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Divider(height: 1, thickness: 1, color: AppColors.gray50),
        const SizedBox(height: 20),
        Text(
          '예약·취소 안내',
          style: AppTextStyles.title14SemiBold.copyWith(
            color: AppColors.gray800,
          ),
        ),
        const SizedBox(height: 10),
        _CollapsedAgreementCard(
          label: '예약 시 주의사항을 확인하고 동의합니다.',
          body:
              '예약 확정 전에는 예약을 취소할 수 있으며, 결제 금액은 전액 환불됩니다. 예약 확정 후에는 셀러에게 환불 요청을 보낼 수 있으며, 환불 여부는 정책에 따라 결정됩니다.',
          checked: noticeAgreeChecked,
          onTap: onNoticeAgreeTap,
        ),
        const SizedBox(height: 20),
        Text(
          '개인정보 수집·이용 동의',
          style: AppTextStyles.title14SemiBold.copyWith(
            color: AppColors.gray800,
          ),
        ),
        const SizedBox(height: 10),
        _CollapsedAgreementCard(
          label: '개인정보 수집·이용에 동의합니다.',
          body:
              '예약 및 상담 진행을 위해 이름, 연락처 등 필요한 정보를 수집·이용합니다. 수집한 정보는 예약 확인, 상담 진행 및 관련 안내 목적으로만 사용됩니다. 개인정보는 관련 법령 및 서비스 정책에 따라 보관 후 안전하게 파기됩니다.',
          checked: privacyAgreeChecked,
          onTap: onPrivacyAgreeTap,
        ),
      ],
    );
  }
}

class _CollapsedAgreementCard extends StatefulWidget {
  const _CollapsedAgreementCard({
    required this.label,
    required this.body,
    required this.checked,
    required this.onTap,
  });

  final String label;
  final String body;
  final bool checked;
  final VoidCallback onTap;

  @override
  State<_CollapsedAgreementCard> createState() =>
      _CollapsedAgreementCardState();
}

class _CollapsedAgreementCardState extends State<_CollapsedAgreementCard> {
  var _expanded = true;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      height: _expanded ? 140 : 51,
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.coolGray200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggleExpanded,
            child: Container(
              height: _expanded ? 51 : 49,
              color: AppColors.coolGray50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onTap,
                      child: Row(
                        children: [
                          AppCheckBox(
                            state: widget.checked
                                ? AppCheckBoxState.selected
                                : AppCheckBoxState.normal,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.body12Medium.copyWith(
                                color: AppColors.gray800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 16,
                    color: AppColors.gray500,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    widget.body,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _toggleExpanded() {
    setState(() => _expanded = !_expanded);
  }
}

class _QuestionCounterCard extends StatelessWidget {
  const _QuestionCounterCard({
    required this.count,
    required this.pricePerQuestion,
    required this.maxQuestionCount,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int count;
  final int pricePerQuestion;
  final int maxQuestionCount;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 77,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.gray50),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '질문 개수',
                  style: AppTextStyles.title14SemiBold.copyWith(
                    color: AppColors.gray800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '질문 1개당 ${_formatPrice(pricePerQuestion)}',
                  style: AppTextStyles.body12Regular.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 106,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                QuantityButton(
                  type: QuantityButtonType.remove,
                  state: count <= 1
                      ? QuantityButtonState.disabled
                      : QuantityButtonState.normal,
                  onTap: onDecrease,
                ),
                Text(
                  '$count',
                  style: AppTextStyles.title16SemiBold.copyWith(
                    color: AppColors.gray900,
                  ),
                ),
                QuantityButton(
                  type: QuantityButtonType.add,
                  state: count >= maxQuestionCount
                      ? QuantityButtonState.disabled
                      : QuantityButtonState.normal,
                  onTap: onIncrease,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionTotalCard extends StatelessWidget {
  const _QuestionTotalCard({required this.totalPrice});

  final int totalPrice;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 43,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.coolGray50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '총 결제 금액',
            style: AppTextStyles.body12Medium.copyWith(
              color: AppColors.gray700,
            ),
          ),
          Text(
            _formatPrice(totalPrice),
            style: AppTextStyles.body12SemiBold.copyWith(
              color: AppColors.primary500,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionDateSelector extends StatelessWidget {
  const _QuestionDateSelector({
    required this.dates,
    required this.selectedIndex,
    required this.onDateTap,
  });

  final List<QuestionBookingDateOption> dates;
  final int selectedIndex;
  final ValueChanged<int> onDateTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '${(dates.isEmpty ? DateTime.now() : dates[selectedIndex.clamp(0, dates.length - 1)].date ?? DateTime.now()).month}월',
          textAlign: TextAlign.center,
          style: AppTextStyles.title18SemiBold.copyWith(
            color: AppColors.gray900,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 86,
          child: Row(
            children: [
              for (var index = 0; index < dates.length; index++)
                Expanded(
                  child: _QuestionDateItem(
                    date: dates[index],
                    selected: selectedIndex == index && dates[index].available,
                    onTap: () => onDateTap(index),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuestionDateItem extends StatelessWidget {
  const _QuestionDateItem({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final QuestionBookingDateOption date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelColor = selected ? AppColors.primary500 : AppColors.gray300;
    final dayColor = selected
        ? AppColors.primary500
        : date.available
        ? AppColors.gray600
        : AppColors.gray300;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: date.available ? onTap : null,
      child: Column(
        children: [
          SizedBox(
            height: 42,
            child: Center(
              child: Text(
                date.weekday,
                style: AppTextStyles.title14Regular.copyWith(color: labelColor),
              ),
            ),
          ),
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary200 : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Text(
              date.day,
              style:
                  (selected
                          ? AppTextStyles.title14SemiBold
                          : AppTextStyles.title14Medium)
                      .copyWith(color: dayColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _Division extends StatelessWidget {
  const _Division();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 8,
      width: double.infinity,
      child: ColoredBox(color: AppColors.gray50),
    );
  }
}

class _HomeIndicator extends StatelessWidget {
  const _HomeIndicator();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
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
