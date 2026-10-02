import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'contact_method_button.dart';
import 'reservation_input.dart';

enum ContactInputType {
  call,
  kakao;

  bool get isKakao => this == ContactInputType.kakao;
}

enum ContactInputSelect {
  time,
  question;

  bool get isTime => this == ContactInputSelect.time;
}

enum ContactInputOptionCount {
  one,
  two;

  bool get hasTwoOptions => this == ContactInputOptionCount.two;
}

class ContactInput extends StatelessWidget {
  const ContactInput({
    super.key,
    this.type = ContactInputType.call,
    this.select = ContactInputSelect.time,
    this.state = ReservationInputState.empty,
    this.optionCount = ContactInputOptionCount.two,
    this.controller,
    this.onChanged,
    this.width = 336,
    this.focusNode,
    this.enabled = true,
  });

  final ContactInputType type;
  final ContactInputSelect select;
  final ReservationInputState state;
  final ContactInputOptionCount optionCount;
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
                _label,
                style: AppTextStyles.title14SemiBold.copyWith(
                  color: AppColors.gray800,
                ),
              ),
              if (select.isTime) ...[
                const SizedBox(height: 10),
                _ContactMethodButtons(type: type, optionCount: optionCount),
              ],
            ],
          ),
          SizedBox(height: select.isTime ? 8 : 10),
          SizedBox(
            height: 51,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              enabled: enabled,
              cursorColor: AppColors.gray800,
              style: AppTextStyles.body12Regular.copyWith(color: _textColor),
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
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (state != ReservationInputState.error) ...[
                SvgPicture.asset(
                  AppAssets.iconInfoGray500,
                  width: 16,
                  height: 16,
                ),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  _helperText,
                  style: AppTextStyles.body12Regular.copyWith(
                    color: state == ReservationInputState.error
                        ? AppColors.red500
                        : AppColors.gray500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String get _label {
    if (select == ContactInputSelect.question) {
      return '답변 받을 카카오톡 정보를 작성해주세요.';
    }

    return '상담 방식을 선택해주세요.';
  }

  String get _placeholder {
    final suffix = state == ReservationInputState.focus ? ' |' : '';

    if (type.isKakao) {
      return '카카오톡 ID 또는 오픈채팅 링크$suffix';
    }

    return '010-0000-0000$suffix';
  }

  String get _helperText {
    if (state == ReservationInputState.error) {
      if (type.isKakao) {
        return '카카오톡 ID 또는 오픈채팅 링크를 입력해주세요.';
      }

      return '전화번호 형식에 맞게 입력해주세요.';
    }

    if (type.isKakao) {
      return '카카오톡 ID로 연락드려요. 아이디 검색이 가능하도록 설정해주세요.';
    }

    return '상담 시간에 이 번호로 연락드려요. 번호가 정확한지 확인해주세요.';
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

class _ContactMethodButtons extends StatelessWidget {
  const _ContactMethodButtons({required this.type, required this.optionCount});

  final ContactInputType type;
  final ContactInputOptionCount optionCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ContactMethodButton(
            label: '전화',
            state: _buttonState(ContactInputType.call),
            width: double.infinity,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ContactMethodButton(
            label: '카톡',
            state: _buttonState(ContactInputType.kakao),
            width: double.infinity,
          ),
        ),
      ],
    );
  }

  ContactMethodButtonState _buttonState(ContactInputType buttonType) {
    if (!optionCount.hasTwoOptions && buttonType != type) {
      return ContactMethodButtonState.disabled;
    }

    if (buttonType == type) {
      return ContactMethodButtonState.selected;
    }

    return ContactMethodButtonState.normal;
  }
}
