import '../../../core/formatters/phone_number_formatter.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/booking_info_card.dart';
import '../../../core/widgets/booking_progress_bar.dart';
import '../../../core/widgets/caution_panel.dart';
import '../../../core/widgets/daily_tarot_picker.dart';
import '../../../core/widgets/contact_method_button.dart';
import '../../../core/widgets/nav_bar_top.dart';
import '../../../core/widgets/sub_button.dart';
import '../../../core/widgets/time_button.dart';
import '../../../core/widgets/type_list_card.dart';
import 'time_booking_api.dart';

class TimeBookingHeader extends StatelessWidget {
  const TimeBookingHeader({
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

class TimeBookingContent extends StatelessWidget {
  const TimeBookingContent({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onOptionTap,
  });

  final List<TimeBookingOption> options;
  final int? selectedIndex;
  final ValueChanged<int> onOptionTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:
            [
                  const _TimeBookingGuide(),
                  const SizedBox(height: 28),
                  const _Division(),
                  const SizedBox(height: 28),
                  Text(
                    '상담 시간 선택',
                    style: AppTextStyles.title16SemiBold.copyWith(
                      color: AppColors.gray900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (var index = 0; index < options.length; index++) ...[
                    TypeListCard(
                      width: double.infinity,
                      title: options[index].title,
                      price: options[index].price,
                      description: options[index].description,
                      selected: selectedIndex == index,
                      onTap: () => onOptionTap(index),
                    ),
                    if (index != options.length - 1) const SizedBox(height: 10),
                  ],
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
}

class BookingScheduleContent extends StatelessWidget {
  const BookingScheduleContent({
    super.key,
    required this.dates,
    required this.selectedDateIndex,
    required this.timeSlots,
    required this.selectedTimeIndex,
    required this.durationMinutes,
    required this.onDateTap,
    required this.onTimeTap,
  });

  final List<BookingDateOption> dates;
  final int selectedDateIndex;
  final List<BookingTimeSlot> timeSlots;
  final int? selectedTimeIndex;
  final int? durationMinutes;
  final ValueChanged<int> onDateTap;
  final ValueChanged<int> onTimeTap;

  @override
  Widget build(BuildContext context) {
    final selectedTime =
        selectedTimeIndex == null || selectedTimeIndex! >= timeSlots.length
        ? '시간을 선택해주세요'
        : _displayTime(timeSlots[selectedTimeIndex!].label);

    return Padding(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
            child: _DateSelector(
              dates: dates,
              selectedIndex: selectedDateIndex,
              onDateTap: onDateTap,
            ),
          ),
          const SizedBox(height: 28),
          const _Division(),
          const SizedBox(height: 28),
          _TimeSlotSection(
            slots: timeSlots,
            selectedIndex: selectedTimeIndex,
            onTimeTap: onTimeTap,
          ),
          const SizedBox(height: 28),
          const _Division(),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SelectedScheduleCard(
              selectedTime: selectedTime,
              selectedDate: _displayDate(),
            ),
          ),
        ],
      ),
    );
  }

  String _displayTime(String value) {
    final slot = timeSlots.where((slot) => slot.label == value).firstOrNull;
    if (slot?.startsAt != null && slot?.endsAt != null) {
      return slot!.displayRange;
    }
    final parts = value.split(':');
    if (parts.length != 2) {
      return value;
    }
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return value;
    if (durationMinutes == null) {
      return '$hour시 ${minute.toString().padLeft(2, '0')}분';
    }
    final endMinutes = hour * 60 + minute + durationMinutes!;
    final nextDay = endMinutes >= 24 * 60 ? '다음 날 ' : '';
    return '$hour시 ${minute.toString().padLeft(2, '0')}분 - '
        '$nextDay${endMinutes ~/ 60 % 24}시 ${(endMinutes % 60).toString().padLeft(2, '0')}분';
  }

  String _displayDate() {
    if (dates.isEmpty) return '날짜를 선택해주세요';
    final selected = dates[selectedDateIndex.clamp(0, dates.length - 1)];
    final date = selected.date;
    if (date == null) {
      return selected.label ?? '${selected.day}일 ${selected.weekday}';
    }
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    return '${date.month}월 ${date.day}일 ${weekdays[date.weekday - 1]}요일';
  }
}

class BookingInfoInputContent extends StatelessWidget {
  const BookingInfoInputContent({
    super.key,
    required this.contactMethod,
    required this.subject,
    required this.samePhoneChecked,
    required this.noticeAgreeChecked,
    required this.privacyAgreeChecked,
    required this.onContactMethodChanged,
    required this.onSubjectChanged,
    required this.onSamePhoneTap,
    required this.onNoticeAgreeTap,
    required this.onPrivacyAgreeTap,
    this.customerNameController,
    this.contactValueController,
    this.currentSituationController,
    this.notifyPhoneController,
    this.topicOtherController,
    this.preQuestionFields,
    this.currentSituationEnabled = true,
    this.submitLabel = '다음',
    this.showExpandedAgreements = true,
    this.availableContactMethods = BookingContactMethod.values,
    this.availableSubjects = BookingSubject.values,
    this.customerNameError,
    this.contactNumberError,
    this.contactFieldKey,
    this.noticeFieldKey,
    this.currentSituationError,
    this.topicOtherError,
    this.noticeNumberError,
    this.onSubmit,
  });

  final BookingContactMethod contactMethod;
  final BookingSubject subject;
  final bool samePhoneChecked;
  final bool noticeAgreeChecked;
  final bool privacyAgreeChecked;
  final ValueChanged<BookingContactMethod> onContactMethodChanged;
  final ValueChanged<BookingSubject> onSubjectChanged;
  final VoidCallback onSamePhoneTap;
  final VoidCallback onNoticeAgreeTap;
  final VoidCallback onPrivacyAgreeTap;
  final TextEditingController? customerNameController;
  final TextEditingController? contactValueController;
  final TextEditingController? currentSituationController;
  final TextEditingController? notifyPhoneController;
  final TextEditingController? topicOtherController;
  final Widget? preQuestionFields;
  final bool currentSituationEnabled;
  final String submitLabel;
  final bool showExpandedAgreements;
  final List<BookingContactMethod> availableContactMethods;
  final List<BookingSubject> availableSubjects;
  final String? customerNameError;
  final String? contactNumberError;
  final Key? contactFieldKey;
  final Key? noticeFieldKey;
  final String? currentSituationError;
  final String? topicOtherError;
  final String? noticeNumberError;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
            child: _BookingSection(
              title: '예약자 정보',
              subtitle: '상담 진행에 필요한 정보를 입력해주세요.',
              children: [
                _LabeledTextBox(
                  label: '상담에서 사용할 이름을 알려주세요.',
                  placeholder: '닉네임 또는 이름',
                  controller: customerNameController ?? TextEditingController(),
                  errorText: customerNameError,
                ),
                _ContactMethodInput(
                  key: contactFieldKey,
                  contactMethod: contactMethod,
                  availableMethods: availableContactMethods,
                  controller: contactValueController ?? TextEditingController(),
                  errorText: contactNumberError,
                  onChanged: onContactMethodChanged,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const _Division(),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _BookingSection(
              title: '사전 질문',
              subtitle: '원활한 상담을 위해 상담사가 요청한 내용을 작성해주세요.',
              children: [
                if (availableSubjects.isNotEmpty)
                  _SubjectQuestionInput(
                    subject: subject,
                    subjects: availableSubjects,
                    topicOtherController:
                        topicOtherController ?? TextEditingController(),
                    topicOtherError: topicOtherError,
                    onChanged: onSubjectChanged,
                  ),
                if (currentSituationEnabled)
                  _LabeledTextBox(
                    label: '현재 상황을 자세히 알려주세요.',
                    placeholder: '현재 상황과 고민을 구체적으로 작성해주세요.',
                    controller:
                        currentSituationController ?? TextEditingController(),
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
            child: _BookingSection(
              title: '예약 안내 연락처',
              subtitle:
                  '예약 안내와 다음 결제 시 이전 결제 정보 확인에 사용돼요.\n정확한 휴대폰 번호를 입력해주세요.',
              children: [
                _LabeledTextBox(
                  key: noticeFieldKey,
                  isPhone: true,
                  label: '휴대폰 번호',
                  placeholder: '010-0000-0000',
                  controller: notifyPhoneController ?? TextEditingController(),
                  filled: true,
                  errorText: noticeNumberError,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: _SamePhoneCheck(
                    enabled: contactMethod == BookingContactMethod.call,
                    checked: samePhoneChecked,
                    onTap: onSamePhoneTap,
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
            child: _AgreementSection(
              noticeAgreeChecked: noticeAgreeChecked,
              privacyAgreeChecked: privacyAgreeChecked,
              onNoticeAgreeTap: onNoticeAgreeTap,
              onPrivacyAgreeTap: onPrivacyAgreeTap,
              expanded: showExpandedAgreements,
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
}

class TimeBookingBottomBar extends StatelessWidget {
  const TimeBookingBottomBar({
    super.key,
    required this.enabled,
    this.label = '다음',
    this.onNext,
  });

  final bool enabled;
  final String label;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.baseWhite,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: AppButton(
          label: label,
          width: double.infinity,
          state: enabled ? AppButtonState.normal : AppButtonState.disabled,
          onPressed: enabled ? onNext : null,
        ),
      ),
    );
  }
}

class BookingPaymentContent extends StatelessWidget {
  const BookingPaymentContent({
    super.key,
    required this.duration,
    required this.price,
    required this.date,
    required this.time,
    required this.contactMethod,
    required this.customerName,
    required this.contactValue,
    required this.notifyPhone,
    required this.onProductChange,
    required this.onScheduleChange,
    required this.onInfoChange,
  });

  final String duration;
  final String price;
  final String date;
  final String time;
  final BookingContactMethod contactMethod;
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
                        const BookingInfoRow(title: '상담 종류', value: '시간제'),
                        BookingInfoRow(title: '상담 시간', value: duration),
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
                      textSize: BookingInfoCardTextSize.title14,
                      width: double.infinity,
                      rows: [
                        BookingInfoRow(title: '날짜', value: date),
                        BookingInfoRow(title: '시간', value: time),
                      ],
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
                      textSize: BookingInfoCardTextSize.title14,
                      width: double.infinity,
                      rows: [
                        BookingInfoRow(
                          title: '예약자명',
                          value: _display(customerName),
                        ),
                        BookingInfoRow(title: '상담 방식', value: _contactLabel),
                        BookingInfoRow(
                          title: '상담 연락처',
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

  String get _contactLabel {
    return switch (contactMethod) {
      BookingContactMethod.call => '전화',
      BookingContactMethod.kakao => '카카오톡',
    };
  }

  String _display(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? '-' : trimmed;
  }
}

class PaymentBottomBar extends StatelessWidget {
  const PaymentBottomBar({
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
            Text(
              '결제 후 상담사 승인 시 예약이 최종 확정됩니다.',
              style: AppTextStyles.body12Regular.copyWith(
                color: AppColors.gray600,
              ),
            ),
            const SizedBox(height: 10),
            AppButton(
              label: '$price 결제하기',
              width: double.infinity,
              onPressed: onPaymentTap,
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentCompleteContent extends StatelessWidget {
  const PaymentCompleteContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '결제가 완료되었어요!',
                style: AppTextStyles.title18SemiBold.copyWith(
                  color: AppColors.gray900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '상담사가 예약을 확인한 후 승인하면,\n카카오톡으로 예약 확정 안내를 보내드려요.',
                style: AppTextStyles.body12Regular.copyWith(
                  color: AppColors.gray700,
                ),
              ),
              const SizedBox(height: 20),
              const CautionPanel(
                title: '현재 예약 상태는 승인 대기입니다.',
                body: '상담사가 예약을 승인해야 예약이 확정됩니다.',
                tone: CautionPanelTone.primary,
                width: double.infinity,
              ),
            ],
          ),
        ),
        const _Division(),
        const DailyTarotPicker(),
        const SizedBox(height: 184),
      ],
    );
  }
}

class PaymentCompleteBottomBar extends StatelessWidget {
  const PaymentCompleteBottomBar({
    super.key,
    required this.onReviewTap,
    required this.onMainTap,
  });

  final VoidCallback onReviewTap;
  final VoidCallback onMainTap;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.baseWhite,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(
              label: '예약 정보 확인하기',
              type: AppButtonType.secondary,
              width: double.infinity,
              onPressed: onReviewTap,
            ),
            const SizedBox(height: 8),
            AppButton(
              label: '메인으로 돌아가기',
              width: double.infinity,
              onPressed: onMainTap,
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
                style: AppTextStyles.title18SemiBold.copyWith(
                  color: AppColors.gray900,
                ),
              ),
            ),
            SubButton(label: actionLabel, onTap: onActionTap),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _BookingSection extends StatelessWidget {
  const _BookingSection({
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

class _LabeledTextBox extends StatelessWidget {
  const _LabeledTextBox({
    this.isPhone = false,
    super.key,
    required this.label,
    required this.placeholder,
    required this.controller,
    this.height = 51,
    this.filled = false,
    this.errorText,
  });

  final bool isPhone;
  final String label;
  final String placeholder;
  final TextEditingController controller;
  final double height;
  final bool filled;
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
              keyboardType: isPhone ? TextInputType.phone : null,
              inputFormatters: isPhone ? [const PhoneNumberFormatter()] : null,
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
          const SizedBox(height: 4),
          _ErrorMessage(text: errorText!),
        ],
      ],
    );
  }
}

class _ContactMethodInput extends StatelessWidget {
  const _ContactMethodInput({
    super.key,
    required this.contactMethod,
    required this.availableMethods,
    required this.controller,
    this.errorText,
    required this.onChanged,
  });

  final BookingContactMethod contactMethod;
  final List<BookingContactMethod> availableMethods;
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<BookingContactMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '상담 방식을 선택해주세요.',
          style: AppTextStyles.title14SemiBold.copyWith(
            color: AppColors.gray800,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ContactMethodButton(
                label: '전화',
                width: double.infinity,
                state: _buttonState(BookingContactMethod.call),
                onTap: () => onChanged(BookingContactMethod.call),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ContactMethodButton(
                label: '카톡',
                width: double.infinity,
                state: _buttonState(BookingContactMethod.kakao),
                onTap: () => onChanged(BookingContactMethod.kakao),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _PlainInputBox(
          isPhone: contactMethod == BookingContactMethod.call,
          text: contactMethod == BookingContactMethod.call
              ? '010-0000-0000'
              : '카카오톡 ID 또는 오픈채팅 링크',
          controller: controller,
          filled: contactMethod == BookingContactMethod.call,
          error: errorText != null,
        ),
        const SizedBox(height: 4),
        if (errorText == null)
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 16,
                color: AppColors.gray500,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    contactMethod == BookingContactMethod.call
                        ? '상담 시간에 이 번호로 연락드려요. 번호가 정확한지 확인해주세요.'
                        : '카카오톡 ID로 연락드려요. 아이디 검색이 가능하도록 설정해주세요.',
                    maxLines: 1,
                    softWrap: false,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: AppColors.gray500,
                    ),
                  ),
                ),
              ),
            ],
          )
        else
          _ErrorMessage(text: errorText!),
      ],
    );
  }

  ContactMethodButtonState _buttonState(BookingContactMethod method) {
    final selectableMethods = {
      ...availableMethods,
      BookingContactMethod.call,
      BookingContactMethod.kakao,
    };
    if (!selectableMethods.contains(method)) {
      return ContactMethodButtonState.disabled;
    }
    return contactMethod == method
        ? ContactMethodButtonState.selected
        : ContactMethodButtonState.normal;
  }
}

class _SubjectQuestionInput extends StatelessWidget {
  const _SubjectQuestionInput({
    required this.subject,
    required this.subjects,
    required this.topicOtherController,
    this.topicOtherError,
    required this.onChanged,
  });

  final BookingSubject subject;
  final List<BookingSubject> subjects;
  final TextEditingController topicOtherController;
  final String? topicOtherError;
  final ValueChanged<BookingSubject> onChanged;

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
            for (var index = 0; index < _displaySubjects.length; index++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == _displaySubjects.length - 1 ? 0 : 8,
                  ),
                  child: ContactMethodButton(
                    label: _displaySubjects[index].label,
                    size: ContactMethodButtonSize.small,
                    width: double.infinity,
                    state: subject == _displaySubjects[index]
                        ? ContactMethodButtonState.selected
                        : ContactMethodButtonState.normal,
                    onTap: () => onChanged(_displaySubjects[index]),
                  ),
                ),
              ),
          ],
        ),
        if (subject.isOther) ...[
          const SizedBox(height: 8),
          _PlainInputBox(
            text: '상담 주제를 직접 입력해주세요.',
            controller: topicOtherController,
            error: topicOtherError != null,
          ),
          if (topicOtherError != null) ...[
            const SizedBox(height: 4),
            _ErrorMessage(text: topicOtherError!),
          ],
        ],
      ],
    );
  }

  List<BookingSubject> get _displaySubjects => subjects;
}

class _PlainInputBox extends StatelessWidget {
  const _PlainInputBox({
    this.isPhone = false,
    required this.text,
    this.controller,
    this.filled = false,
    this.error = false,
  });

  final bool isPhone;
  final String text;
  final TextEditingController? controller;
  final bool filled;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SizedBox(
        height: 51,
        width: double.infinity,
        child: TextField(
          controller: controller,
          keyboardType: isPhone ? TextInputType.phone : null,
          inputFormatters: isPhone ? [const PhoneNumberFormatter()] : null,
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
                color: error ? AppColors.red500 : AppColors.gray200,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: error ? AppColors.red500 : AppColors.primary500,
              ),
            ),
          ),
          style: AppTextStyles.body12Regular.copyWith(color: AppColors.gray800),
        ),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: AppTextStyles.body12Regular.copyWith(color: AppColors.red500),
      ),
    );
  }
}

class _SamePhoneCheck extends StatelessWidget {
  const _SamePhoneCheck({
    required this.enabled,
    required this.checked,
    required this.onTap,
  });

  final bool enabled;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '상담 전화번호와 동일',
            style: AppTextStyles.body12Medium.copyWith(
              color: enabled ? AppColors.primary500 : AppColors.gray300,
            ),
          ),
          const SizedBox(width: 8),
          AppCheckBox(
            state: !enabled
                ? AppCheckBoxState.disabled
                : checked
                ? AppCheckBoxState.selected
                : AppCheckBoxState.normal,
          ),
        ],
      ),
    );
  }
}

class _AgreementSection extends StatelessWidget {
  const _AgreementSection({
    required this.noticeAgreeChecked,
    required this.privacyAgreeChecked,
    required this.onNoticeAgreeTap,
    required this.onPrivacyAgreeTap,
    required this.expanded,
  });

  final bool noticeAgreeChecked;
  final bool privacyAgreeChecked;
  final VoidCallback onNoticeAgreeTap;
  final VoidCallback onPrivacyAgreeTap;
  final bool expanded;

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
        _AgreementCard(
          label: '예약 시 주의사항을 확인하고 동의합니다.',
          body:
              '예약 확정 전에는 예약을 취소할 수 있으며, 결제 금액은 전액 환불됩니다. 예약 확정 후에는 셀러에게 환불 요청을 보낼 수 있으며, 환불 여부는 정책에 따라 결정됩니다.',
          checked: noticeAgreeChecked,
          onTap: onNoticeAgreeTap,
          expanded: expanded,
        ),
        const SizedBox(height: 20),
        Text(
          '개인정보 수집·이용 동의',
          style: AppTextStyles.title14SemiBold.copyWith(
            color: AppColors.gray800,
          ),
        ),
        const SizedBox(height: 10),
        _AgreementCard(
          label: '개인정보 수집·이용에 동의합니다.',
          body:
              '예약 및 상담 진행을 위해 이름, 연락처 등 필요한 정보를 수집·이용합니다. 수집한 정보는 예약 확인, 상담 진행 및 관련 안내 목적으로만 사용됩니다. 개인정보는 관련 법령 및 서비스 정책에 따라 보관 후 안전하게 파기됩니다.',
          checked: privacyAgreeChecked,
          onTap: onPrivacyAgreeTap,
          expanded: expanded,
        ),
      ],
    );
  }
}

class _AgreementCard extends StatefulWidget {
  const _AgreementCard({
    required this.label,
    required this.body,
    required this.checked,
    required this.onTap,
    required this.expanded,
  });

  final String label;
  final String body;
  final bool checked;
  final VoidCallback onTap;
  final bool expanded;

  @override
  State<_AgreementCard> createState() => _AgreementCardState();
}

class _AgreementCardState extends State<_AgreementCard> {
  late var _expanded = widget.expanded;

  @override
  void didUpdateWidget(covariant _AgreementCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded != widget.expanded) {
      _expanded = widget.expanded;
    }
  }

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
              color: AppColors.coolGray200,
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

class _DateSelector extends StatelessWidget {
  const _DateSelector({
    required this.dates,
    required this.selectedIndex,
    required this.onDateTap,
  });

  final List<BookingDateOption> dates;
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
                  child: _DateItem(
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

class _DateItem extends StatelessWidget {
  const _DateItem({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final BookingDateOption date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: date.available ? onTap : null,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 42,
            child: Center(
              child: Text(
                date.weekday,
                style: AppTextStyles.title14Regular.copyWith(
                  color: selected ? AppColors.primary500 : AppColors.gray300,
                ),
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
              style: AppTextStyles.title14Medium.copyWith(
                color: !date.available
                    ? AppColors.gray300
                    : selected
                    ? AppColors.primary500
                    : AppColors.gray600,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeSlotSection extends StatelessWidget {
  const _TimeSlotSection({
    required this.slots,
    required this.selectedIndex,
    required this.onTimeTap,
  });

  final List<BookingTimeSlot> slots;
  final int? selectedIndex;
  final ValueChanged<int> onTimeTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            '예약 가능한 시작 시간',
            style: AppTextStyles.title16SemiBold.copyWith(
              color: AppColors.gray900,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              mainAxisExtent: 39,
            ),
            itemCount: slots.length,
            itemBuilder: (context, index) => TimeButton(
              width: double.infinity,
              label: _timeSlotLabel(slots[index].label),
              state: !slots[index].available
                  ? TimeButtonState.disabled
                  : selectedIndex == index
                  ? TimeButtonState.selected
                  : TimeButtonState.normal,
              onTap: () => onTimeTap(index),
            ),
          ),
        ),
      ],
    );
  }
}

String _timeSlotLabel(String value) {
  final parts = value.split(':');
  if (parts.length < 2) {
    return value;
  }
  return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
}

class _SelectedScheduleCard extends StatelessWidget {
  const _SelectedScheduleCard({
    required this.selectedTime,
    required this.selectedDate,
  });

  final String selectedTime;
  final String selectedDate;

  @override
  Widget build(BuildContext context) {
    return Column(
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
          rows: [
            BookingInfoRow(title: '날짜', value: selectedDate),
            BookingInfoRow(title: '시간', value: selectedTime),
          ],
        ),
      ],
    );
  }
}

class _TimeBookingGuide extends StatelessWidget {
  const _TimeBookingGuide();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '시간제 상담',
          style: AppTextStyles.title18SemiBold.copyWith(
            color: AppColors.gray900,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '15분 단위로 상담이 진행되고 있습니다.\n'
          '솔루션까지 진행하는 상담은 30분 상담입니다.\n'
          '시간 추가는 10분 단위로 가능하며\n'
          '10분 추가 시 10,000원입니다.',
          style: AppTextStyles.body12Regular.copyWith(color: AppColors.gray700),
        ),
      ],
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
