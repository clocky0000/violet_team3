import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum SubButtonVariant { primary, neutral, neutralFilled }

class SubButton extends StatelessWidget {
  const SubButton({
    super.key,
    required this.label,
    this.variant = SubButtonVariant.primary,
    this.onTap,
  });

  final String label;
  final SubButtonVariant variant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: BorderRadius.circular(_radius),
          border: _border,
        ),
        child: Text(
          label,
          style: AppTextStyles.body12Medium.copyWith(color: _textColor),
        ),
      ),
    );
  }

  Color get _backgroundColor {
    return switch (variant) {
      SubButtonVariant.primary => AppColors.primary200,
      SubButtonVariant.neutral => AppColors.baseWhite,
      SubButtonVariant.neutralFilled => AppColors.gray200,
    };
  }

  Color get _textColor {
    return switch (variant) {
      SubButtonVariant.primary => AppColors.primary500,
      SubButtonVariant.neutral => AppColors.gray400,
      SubButtonVariant.neutralFilled => AppColors.gray600,
    };
  }

  double get _radius {
    return switch (variant) {
      SubButtonVariant.primary => 4,
      SubButtonVariant.neutral => 50,
      SubButtonVariant.neutralFilled => 4,
    };
  }

  BoxBorder? get _border {
    return switch (variant) {
      SubButtonVariant.primary || SubButtonVariant.neutralFilled => null,
      SubButtonVariant.neutral => Border.all(color: AppColors.gray200),
    };
  }
}
