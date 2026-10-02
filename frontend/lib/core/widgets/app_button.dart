import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum AppButtonType { primary, secondary, neutral }

enum AppButtonSize {
  big(335),
  small(163.5);

  const AppButtonSize(this.defaultWidth);

  final double defaultWidth;
}

enum AppButtonState { normal, pressed, disabled }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.type = AppButtonType.primary,
    this.size = AppButtonSize.big,
    this.state = AppButtonState.normal,
    this.icon = false,
    this.iconSize = 20,
    this.width,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final AppButtonSize size;
  final AppButtonState state;
  final bool icon;
  final double iconSize;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: state == AppButtonState.disabled ? null : onPressed,
      child: Container(
        width: width ?? size.defaultWidth,
        height: 60,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _backgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: _border,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_showsIcon) ...[
              SvgPicture.asset(
                AppAssets.iconAdd,
                width: iconSize,
                height: iconSize,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTextStyles.title16SemiBold.copyWith(color: _textColor),
            ),
          ],
        ),
      ),
    );
  }

  bool get _showsIcon {
    return icon && type == AppButtonType.primary && size == AppButtonSize.big;
  }

  Color get _backgroundColor {
    if (type == AppButtonType.secondary && size == AppButtonSize.big) {
      return state == AppButtonState.pressed
          ? AppColors.primary50
          : AppColors.baseWhite;
    }

    if (type == AppButtonType.neutral && size == AppButtonSize.small) {
      return state == AppButtonState.pressed
          ? AppColors.coolGray500
          : AppColors.coolGray200;
    }

    return switch (state) {
      AppButtonState.normal => AppColors.primary500,
      AppButtonState.pressed => AppColors.primary800,
      AppButtonState.disabled => AppColors.gray300,
    };
  }

  Color get _textColor {
    if (type == AppButtonType.secondary && size == AppButtonSize.big) {
      return AppColors.primary500;
    }

    if (type == AppButtonType.neutral && size == AppButtonSize.small) {
      return AppColors.gray600;
    }

    return AppColors.baseWhite;
  }

  BoxBorder? get _border {
    if (type == AppButtonType.secondary && size == AppButtonSize.big) {
      return Border.all(color: AppColors.primary500);
    }

    return null;
  }
}
