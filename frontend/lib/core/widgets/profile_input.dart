import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'reservation_input.dart';
import 'toggle_button.dart';

enum ProfileInputCount {
  one,
  two,
  toggle;

  bool get hasTwoFields => this != ProfileInputCount.one;
  bool get showsRequired => this != ProfileInputCount.toggle;
  bool get showsToggle => this == ProfileInputCount.toggle;
}

class ProfileInput extends StatelessWidget {
  const ProfileInput({
    super.key,
    this.count = ProfileInputCount.one,
    this.state = ReservationInputState.empty,
    this.label = 'Label',
    this.helperText = 'Helper Text',
    this.placeholder = 'Placeholder',
    this.primaryPlaceholder,
    this.message = 'Text',
    this.reserveMessageSpace = true,
    this.primaryController,
    this.secondaryController,
    this.onPrimaryChanged,
    this.onSecondaryChanged,
    this.width = 335,
    this.primaryFocusNode,
    this.secondaryFocusNode,
    this.enabled = true,
  });

  final ProfileInputCount count;
  final ReservationInputState state;
  final String label;
  final String helperText;
  final String placeholder;
  final String? primaryPlaceholder;
  final String message;
  final bool reserveMessageSpace;
  final TextEditingController? primaryController;
  final TextEditingController? secondaryController;
  final ValueChanged<String>? onPrimaryChanged;
  final ValueChanged<String>? onSecondaryChanged;
  final double width;
  final FocusNode? primaryFocusNode;
  final FocusNode? secondaryFocusNode;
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.title16SemiBold.copyWith(
                      color: AppColors.gray800,
                    ),
                  ),
                  if (count.showsRequired) ...[
                    const SizedBox(width: 4),
                    Text(
                      '*',
                      style: AppTextStyles.title16SemiBold.copyWith(
                        color: AppColors.primary500,
                      ),
                    ),
                  ],
                  if (count.showsToggle) ...[
                    const SizedBox(width: 16),
                    const ToggleButton(),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                helperText,
                style: AppTextStyles.body12Regular.copyWith(
                  color: AppColors.gray500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _ProfileTextField(
            controller: primaryController,
            focusNode: primaryFocusNode,
            onChanged: onPrimaryChanged,
            enabled: enabled,
            placeholder: _primaryPlaceholder,
            state: state,
            focused: state == ReservationInputState.focus,
          ),
          if (count.hasTwoFields) ...[
            const SizedBox(height: 8),
            _ProfileTextField(
              controller: secondaryController,
              focusNode: secondaryFocusNode,
              onChanged: onSecondaryChanged,
              enabled: enabled,
              placeholder: placeholder,
              state: state,
              focused: false,
            ),
          ],
          if (reserveMessageSpace || state == ReservationInputState.error) ...[
            const SizedBox(height: 4),
            Text(
              message,
              style: AppTextStyles.body12Regular.copyWith(
                color: state == ReservationInputState.error
                    ? AppColors.red500
                    : Colors.transparent,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String get _primaryPlaceholder {
    if (state == ReservationInputState.focus) {
      return '${primaryPlaceholder ?? placeholder} |';
    }

    return primaryPlaceholder ?? placeholder;
  }
}

class _ProfileTextField extends StatelessWidget {
  const _ProfileTextField({
    required this.placeholder,
    required this.state,
    required this.focused,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.enabled = true,
  });

  final String placeholder;
  final ReservationInputState state;
  final bool focused;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 51,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        enabled: enabled,
        cursorColor: AppColors.gray800,
        style: AppTextStyles.body12Regular.copyWith(color: _textColor),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: AppTextStyles.body12Regular.copyWith(color: _textColor),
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
    );
  }

  Color get _borderColor {
    if (focused) {
      return AppColors.primary500;
    }

    return switch (state) {
      ReservationInputState.error => AppColors.red500,
      ReservationInputState.empty ||
      ReservationInputState.filled ||
      ReservationInputState.focus => AppColors.gray200,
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
