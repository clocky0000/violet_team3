import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum ReservationInputHeight {
  standard,
  high;

  bool get isHigh => this == ReservationInputHeight.high;
}

enum ReservationInputState {
  empty,
  filled,
  focus,
  error;

  bool get hasValueColor => this != ReservationInputState.empty;
}

class ReservationInput extends StatelessWidget {
  const ReservationInput({
    super.key,
    this.label = 'Label',
    this.showLabel = true,
    this.labelStyle,
    this.placeholder = 'Placeholder',
    this.message = 'Text',
    this.reserveMessageSpace = true,
    this.height = ReservationInputHeight.standard,
    this.state = ReservationInputState.empty,
    this.controller,
    this.onChanged,
    this.width = 335,
    this.focusNode,
    this.enabled = true,
    this.scrollPadding = const EdgeInsets.all(20),
  });

  final String label;
  final bool showLabel;
  final TextStyle? labelStyle;
  final String placeholder;
  final String message;
  final bool reserveMessageSpace;
  final ReservationInputHeight height;
  final ReservationInputState state;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final double width;
  final FocusNode? focusNode;
  final bool enabled;
  final EdgeInsets scrollPadding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showLabel) ...[
            Text(
              label,
              style: (labelStyle ?? AppTextStyles.title14SemiBold).copyWith(
                color: AppColors.gray800,
              ),
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            height: height.isHigh ? 102 : 52,
            child: TextField(
              controller: controller,
              scrollPadding: scrollPadding,
              focusNode: focusNode,
              onChanged: onChanged,
              enabled: enabled,
              maxLines: height.isHigh ? null : 1,
              expands: height.isHigh,
              textAlignVertical: height.isHigh
                  ? TextAlignVertical.top
                  : TextAlignVertical.center,
              cursorColor: AppColors.gray800,
              style: AppTextStyles.body12Regular.copyWith(color: _textColor),
              decoration: InputDecoration(
                hintText: placeholder,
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
