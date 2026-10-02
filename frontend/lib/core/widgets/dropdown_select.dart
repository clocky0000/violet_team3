import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

enum DropdownSelectState { empty, selected, focus, error }

class DropdownSelect extends StatelessWidget {
  const DropdownSelect({
    super.key,
    this.label = 'Label',
    this.placeholder = 'Placeholder',
    this.message = 'Text',
    this.reserveMessageSpace = true,
    this.state = DropdownSelectState.empty,
    this.width = 335,
    this.onTap,
  });

  final String label;
  final String placeholder;
  final String message;
  final bool reserveMessageSpace;
  final DropdownSelectState state;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.title16SemiBold.copyWith(
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 51,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.baseWhite,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _borderColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    placeholder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body12Regular.copyWith(
                      color: _textColor,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                AppIcon(
                  name: AppIconName.arrowDown,
                  size: 20,
                  color: AppColors.gray500,
                ),
              ],
            ),
          ),
          if (reserveMessageSpace || state == DropdownSelectState.error) ...[
            const SizedBox(height: 4),
            Text(
              message,
              style: AppTextStyles.body12Regular.copyWith(
                color: state == DropdownSelectState.error
                    ? AppColors.red500
                    : Colors.transparent,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return content;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: content,
    );
  }

  Color get _borderColor {
    return switch (state) {
      DropdownSelectState.focus => AppColors.primary500,
      DropdownSelectState.error => AppColors.red500,
      DropdownSelectState.empty ||
      DropdownSelectState.selected => AppColors.gray200,
    };
  }

  Color get _textColor {
    return switch (state) {
      DropdownSelectState.selected ||
      DropdownSelectState.focus => AppColors.gray800,
      DropdownSelectState.empty ||
      DropdownSelectState.error => AppColors.gray300,
    };
  }
}
