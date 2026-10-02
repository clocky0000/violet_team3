import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum TimeButtonState { normal, selected, disabled }

class TimeButton extends StatelessWidget {
  const TimeButton({
    super.key,
    required this.label,
    this.state = TimeButtonState.normal,
    this.width = 77.75,
    this.onTap,
  });

  final String label;
  final TimeButtonState state;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: state == TimeButtonState.disabled ? null : onTap,
      child: Container(
        width: width,
        height: 39,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body12Medium.copyWith(color: _textColor),
        ),
      ),
    );
  }

  Color get _backgroundColor {
    return switch (state) {
      TimeButtonState.normal => AppColors.coolGray200,
      TimeButtonState.selected => AppColors.primary900,
      TimeButtonState.disabled => AppColors.gray200,
    };
  }

  Color get _textColor {
    return switch (state) {
      TimeButtonState.normal => AppColors.gray600,
      TimeButtonState.selected => AppColors.baseWhite,
      TimeButtonState.disabled => AppColors.gray300,
    };
  }
}
