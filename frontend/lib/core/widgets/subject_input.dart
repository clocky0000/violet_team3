import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'contact_method_button.dart';
import 'reservation_input.dart';

enum SubjectInputSelect {
  love('연애운'),
  reunion('재회운'),
  pass('합격운'),
  etc('기타');

  const SubjectInputSelect(this.label);

  final String label;

  bool get isEtc => this == SubjectInputSelect.etc;
}

class SubjectInput extends StatelessWidget {
  const SubjectInput({
    super.key,
    this.select = SubjectInputSelect.love,
    this.state = ReservationInputState.empty,
    this.controller,
    this.onChanged,
    this.width = 335,
    this.focusNode,
    this.enabled = true,
  });

  final SubjectInputSelect select;
  final ReservationInputState state;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final double width;
  final FocusNode? focusNode;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '어떤 주제로 상담받고 싶나요?',
                style: AppTextStyles.title14SemiBold.copyWith(
                  color: AppColors.gray800,
                ),
              ),
              const SizedBox(height: 10),
              _SubjectButtons(select: select),
              if (select.isEtc) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 51,
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    enabled: enabled,
                    cursorColor: AppColors.gray800,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: _textColor,
                    ),
                    decoration: InputDecoration(
                      hintText: _placeholder,
                      hintStyle: AppTextStyles.body12Regular.copyWith(
                        color: _textColor,
                      ),
                      filled: true,
                      fillColor: AppColors.baseWhite,
                      contentPadding: const EdgeInsets.all(16),
                      border: _border,
                      enabledBorder: _border,
                      focusedBorder: _border,
                      errorBorder: _border,
                      focusedErrorBorder: _border,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _message,
            style: AppTextStyles.body12Regular.copyWith(
              color: state == ReservationInputState.error
                  ? AppColors.red500
                  : Colors.transparent,
            ),
          ),
        ],
      ),
    );
  }

  String get _placeholder {
    final suffix = state == ReservationInputState.focus ? ' |' : '';
    return '상담 주제를 직접 입력해주세요.$suffix';
  }

  String get _message {
    if (state != ReservationInputState.error) {
      return 'Text';
    }

    if (select.isEtc) {
      return '상담 주제를 입력해주세요.';
    }

    return '상담 주제를 선택해주세요.';
  }

  Color get _borderColor {
    return switch (state) {
      ReservationInputState.focus => AppColors.primary500,
      ReservationInputState.error => AppColors.red500,
      ReservationInputState.empty ||
      ReservationInputState.filled => AppColors.gray200,
    };
  }

  Color get _textColor {
    return state.hasValueColor ? AppColors.gray800 : AppColors.gray300;
  }

  OutlineInputBorder get _border {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: _borderColor),
    );
  }
}

class _SubjectButtons extends StatelessWidget {
  const _SubjectButtons({required this.select});

  final SubjectInputSelect select;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: SubjectInputSelect.values
          .map(
            (subject) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: subject == SubjectInputSelect.values.last ? 0 : 8,
                ),
                child: _SubjectButton(
                  label: subject.label,
                  selected: subject == select,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _SubjectButton extends StatelessWidget {
  const _SubjectButton({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ContactMethodButton(
      label: label,
      size: ContactMethodButtonSize.small,
      state: selected
          ? ContactMethodButtonState.selected
          : ContactMethodButtonState.normal,
      width: double.infinity,
    );
  }
}
